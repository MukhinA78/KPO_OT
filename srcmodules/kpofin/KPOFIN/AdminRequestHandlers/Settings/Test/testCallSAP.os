package KPOFIN::AdminRequestHandlers::Settings::Test

public object testCallSAP inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Dynamic		settings	=	$KPOFIN.Utils.getSAPSettings( prgCtx )
		if IsUndefined(settings)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( assoc{"ok": false, "errMsg": "Error: Can't read settings"} ) )
		end
		
		dynamic data = Web.FromJSON( r.data )
		
		RecArray IT_DOCUMENTS = RecArray.Create({"BUKRS", "BELNR", "GJAHR"})
		Assoc row
		for row in data
			RecArray.AddRecord(IT_DOCUMENTS, {row.BUKRS, row.BELNR, row.GJAHR})
		end
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams( 
									prgCtx, settings.SAPSystem, 
									"", settings.SAPFM,
								assoc{	settings.InputParamName: assoc{"name" : settings.InputParamName, "value":IT_DOCUMENTS}},
									
									settings.OutputParamName )
		if !SAPData.ok
			echo (SAPData.errMsg)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( SAPData ) )
		end
		echo (Str.TAB, Str.Catenate(RecArray.FieldNames(SAPData.SAPreturn), Str.TAB))
		Record rec
		for rec in SAPData.SAPreturn
			echo (Str.TAB, Str.Catenate(RecArray.GetRecord(rec), Str.TAB))
		end
		
		
		// from file performance test
		/*
		Assoc performData = ._readDataFromFile("c:\\OPENTEXT\\temp\\fin\\EXPORT_107_BKPF.XLSX")
		Dynamic startTime = Date.Tick(), stopTime
		if performData.ok
			SAPData = $SSCommon.Utils.CallSAPRFCMultiParams( 
									prgCtx, sapSettings.SAPSystem, 
									"", sapSettings.SAPFM,
								assoc{	settings.InputParamName: assoc{"name" : settings.InputParamName, "value":performData.data}},
									
									settings.OutputParamName )
			echo("Perform data lenght: ", length(performData.data))
			stopTime = (Date.Tick() - startTime)/1000.0
			echo("stopTime: ", stopTime)
			echo("sap response lenght: ", length(SAPData.SAPreturn))
		end
		* 
		 */
		//
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( SAPData ) )
	end
	
	private function Assoc _readDataFromFile(String fmpath)
		Assoc rtnval = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		Boolean		ok			= TRUE
		RecArray data = RecArray.Create({"BUKRS", "BELNR", "GJAHR"})
		List l
		Integer row
		Object fileReader
		Dynamic status
		if (ok)
		//read excel
			fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
			status = fileReader.openFile(fmpath)
			if !status.ok
				ok = FALSE
				rtnval = status
				OS.Delete(fileReader)
				//File.Delete(File.StringToFile(fmpath))
			end
		end
		
		if (ok)	
			status = fileReader.readNextRow()
			if !status.ok
				ok = FALSE
				rtnval = status
			end
			if isUndefined(status.row)
				ok = FALSE
				rtnval.ok = ok
				rtnval.errMsg = 'Empty File'
				rtnval = status
				fileReader.closeFile()
				OS.Delete(fileReader)
				//File.Delete(File.StringToFile(fmpath))
			end
		end
		
		if (ok)
			//read column names
			//skip
			//l = status.row		
			//data = List.SetAdd(data, l)
		end
		
		if (ok)
			//read colums data
			status = fileReader.readNextRow()
			if !status.ok
				ok = FALSE
				rtnval = status
				fileReader.closeFile()
				OS.Delete(fileReader)
				//File.Delete(File.StringToFile(fmpath))
			end
			
			while ok && isDefined(status.row)
			
				l = status.row
				//l = List.SetAdd(l, row)
				//data = List.SetAdd(data, l)
				RecArray.AddRecord(data, l)
				row += 1
				status = fileReader.readNextRow()
				
				if !status.ok
					ok = FALSE
					rtnval = status
					fileReader.closeFile()
					OS.Delete(fileReader)
				end
			end //end of column reading
			
			fileReader.closeFile()
			OS.Delete(fileReader)
			//File.Delete(File.StringToFile(fmpath))
		end
		rtnval.data = data
		return rtnval
	end
end
