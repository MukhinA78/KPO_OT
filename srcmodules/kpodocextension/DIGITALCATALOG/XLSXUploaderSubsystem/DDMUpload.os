package DIGITALCATALOG::XLSXUploaderSubsystem

public object DDMUpload inherits DIGITALCATALOG::XLSXUploaderSubsystem::XLSXUploaderSubsystem
	override Boolean	fEnabled = true
	override String		methodName = "DDMUpload"
	override integer	methodID = 1001
	
	public function Assoc Execute( Object prgCtx, Record r )
		
		dynamic rData = Web.FromJSON( r.data )
		if( isUndefined( rData ) || !rData )
			return Assoc{"ok":false, "errMsg" : "Wrong request. Incorrect parameters." }
		end
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
								
		assoc authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
		assoc xlsxResponse = $DIGITALCATALOG.HarvesterUtils.getXLSXDataFromIndex( prgCtx, authData.data.Authorization, fileInfo, cs, xs )
		
		if( !xlsxResponse.ok )
			return Assoc{"ok":true, "errMsg":xlsxResponse.errMsg }
		end
		
		List xlsxData = xlsxResponse.data.data
		if( length( xlsxData ) <= 0 )
			return ._err( "Error. Data wasn't found in XLSX." )
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		// add new header
		
		assoc res = .fillDDMList( prgCtx, con, rData )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return ._err( res.errMsg )
		end
		
		Integer ddmID = res.data
		
		// add new data set
		res = .addNewDataSet( prgCtx, con, ddmID, xlsxData, xs, rData.compliances )
		
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return ._err( res.errMsg )
		end
		
		// Add Data to Dependency Dict 
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		
		return ._ok()
	end
	
	function assoc addNewDataSet(
		object prgCtx,
		CAPICONNECT con,
		integer ddmID,
		List xlsxData,
		dynamic XLSXUploaderSettings,
		list compliances )
		
		dynamic c, row
		string consolidateErrorsStr = ""
		list preparedDataList, consolidateErrors
		
		for row in xlsxData
			
			assoc cell = assoc{
				"ContractorDocNum":undefined,
				"KPODocNum":undefined,
				"DocumentName":undefined,
				"CompaundID":undefined,
				"Discipline":undefined,
				"StatusInt":undefined,
				"StatusText":undefined
			}
			boolean add = true
			for c in compliances
				dynamic val = (  c.xlsxColumn != undefined ) ? row[ c.xlsxColumn + 1 ] : undefined
				cell.( c.column  ) = val
				if( c.isRequired == true && !val )
					add = false
					if!( c.column in consolidateErrors)
						consolidateErrorsStr += str.format( "Column [%1] is empty. ", c.column )
						consolidateErrors = list.setAdd( consolidateErrors, c.column )
					end
				end
			end
			if( add )
				preparedDataList = list.setAdd( preparedDataList, cell )
			end
		end
		
		if( length( preparedDataList ) == 0 )
			return ._err( str.format( "DDM file not contain records available for insert. Possible cause ( %1 )", consolidateErrorsStr ) )
		end
		assoc res
		for row in preparedDataList
			res = $DIGITALCATALOG.DDMUtils.setDDMDocuments( prgCtx, ddmID, row )
			if( !res.ok )
				return ._err( "Wrong data in DDM. Data not saved." )
			end
			integer documentID = res.data[2][1].newDocument
			res = $DIGITALCATALOG.DDMUtils.setDDMDocumentsRoles( prgCtx, documentID, assoc{ \
				"DisciplineID" : undefined, \
				"DisciplineText" : undefined, \
				"RoleID" : undefined, \
				"RoleText" : undefined \
			} )
			if( !res.ok )
				return ._err( "Add role error. Data not saved." )
			end
		end
		
		return ._ok()
	end
	
	function assoc fillDDMList( object prgCtx, CAPICONNECT	con, assoc rData )
		// add new header
		assoc rHeaderData = assoc{
			"ContractorID" : rData.contract,
			"ContractorName" : rData.contractName,
			"ContractID" : rData.contractor,
			"ContractName" : rData.contractorName,
			"ProjectDependency" : rData.projectDependency,
			"ProjectID" : rData.project,
			"ProjectName" : rData.projectName
		}
		assoc res = $DIGITALCATALOG.DDMUtils.setDDMHeader( prgCtx, undefined, rHeaderData )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			._log( "RH::DIGITALCATALOG::DDMUpload: SQL( Set Header For DDM List ) executed with error. []" )
			return ._err( "Error. Perhaps DDM already exists." )
		end
		
		Integer ddmID = res.data[2][1].newDDMID
		return ._ok( ddmID )
	end
end
