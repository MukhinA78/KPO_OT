package WAREHOUSEDOCS::LLRequestHandlers::BulkUpload

public object uploadMRR inherits WAREHOUSEDOCS::LLRequestHandlers::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false }, \
				{ "MRRType", StringType, "accountantID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		List ParseName, ParseName2lvl, ParseName3lvl
		dapinode compound, newDirectCompound
		Dynamic el, el2lvl, el3lvl, SearchNumber, ParentCompound, dbresults
		String query, namePart, WFName, catID, catID_OLD, MRRFolder, pdfName
		Integer mapObj, tempID, currentYearInt, pdfID
		Integer parentNodeID = undefined
		Assoc result, res
		integer count
		Date currentYear = Date.Now()
		
		Assoc settings = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
		
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			retVal.status = [KPOFIN_ERRORS.FileNotUploadToServer]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		String fileName = r.file_filename
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : fileName }
		
		//Parse Name uploading file
		ParseName = Str.Elements(fileInfo.File_filename, ' ')
		for el in ParseName
			integer index = Str.Chr(el, '.pdf')
			if IsDefined(index)
				ParseName2lvl = Str.Elements(el, '_')
				if Length(ParseName2lvl) == 1
					ParseName3lvl = Str.Elements(el, '.')
					for el3lvl in ParseName3lvl
						integer index2 = Str.Chr(el3lvl, 'pdf')
						if !IsDefined(index2)
							SearchNumber = el3lvl
							break
						end
					end
				else
					for el2lvl in ParseName2lvl
						integer index2 = Str.Chr(el2lvl, '.pdf')
						if IsDefined(index2)
							ParseName3lvl = Str.Elements(el2lvl, '.')
							for el3lvl in ParseName3lvl
								integer index3 = Str.Chr(el3lvl, 'pdf')
								if !IsDefined(index3)
									SearchNumber = el3lvl
									break
								end
							end
						else
							namePart += '_'+ el2lvl
						end
					end
				end
			else
				namePart += ' '+ el
			end
		end
		
		if( !isDefined( SearchNumber ) || SearchNumber == "" )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": [WAREHOUSEDOCS_ERRMSG.CouldNotGetSearchNumber] } ) )
		end
		
		SearchNumber = .validateSeq(SearchNumber, "string")
		
		res = $SSCOMMON.Utils.checkingSettingsAttribute(settings, "MRRMapID")
		if !(res.ok)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "status":  res.errMsg } ) )
		end 
		mapObj = settings.MRRMapID//dbresults.data[1].DataID
		
		if (r.MRRType == 'Standard SAP' || r.MRRType == 'High value')
		catID 		= Str.ValueToString(settings.FinanceMRRCategoryID)
		catID_OLD 	= Str.ValueToString(settings.FinanceMRRCategoryID_OLD)
		MRRFolder	= Str.ValueToString(settings.MRRCompoundID)
			//Finding compound document				
			query = "select *	from DTree d ,LLAttrData ll ,DTreeAncestors da " + \
								" where ll.ID = d.DataID and ll.ValInt =" + SearchNumber + \
								" and da.DataID = d.DataID " + \
								" and da.AncestorID =" + MRRFolder + \
								" and ll.DefID in (" + catID + "," + catID_OLD + ") " + \
								" and ll.AttrType = 2 and d.SubType = 136 and d.ExAtt1 is null and d.Deleted = 0"
			
			dbresults = $SSCOMMON.Utils.execSQL( prgCtx, this, query )
			
			if !dbResults.ok or Length(dbresults.data)==0
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": [WAREHOUSEDOCS_ERRMSG.CouldNotGetCompound] + " : " + fileInfo.File_filename } ) )
			end
			
			ParentCompound = dbresults.data[1].DataID
			
			//Get Child PDF files
			query = "select distinct(dt.DataID), dt.Name from DTree dt Inner JOIN DVersData dd ON dd.DocID = dt.DataID " + \
					"where dt.ParentID = "+ Str.ValueToString(ParentCompound)+" and dd.MimeType = 'application/pdf'"
					
			dbresults = $SSCOMMON.Utils.execSQL( prgCtx, this, query )
			
			if !dbResults.ok 
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": [WAREHOUSEDOCS_ERRMSG.DBError] } ) )
			end
			
			compound = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, ParentCompound )
			//if the MP was previously uploaded for a part of the product,  adding new name to file with version
			
			if Length(dbresults.data) == 0
				
				 res = $KPOFIN.Utils.CreateNode( prgCtx, ParentCompound, fileName, fileInfo )
				 WFName = compound.pName
				if !res.ok 
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
				end
					pdfID = res.value.pID
					pdfName = res.value.pNAME
			else
				
				count = 1
				fileName = Str.Replace (fileName, '.pdf', "")
				for el in dbresults.data 
					integer t = Str.Locate(el.Name, fileName)
					if (t == 1)
						count = count + 1
					end
				end
				fileName = fileName+".pdf"
				if (count == 1)
					 res = $KPOFIN.Utils.CreateNode( prgCtx, ParentCompound, fileName, fileInfo )
					 if (res.ok)
					  pdfID = res.value.pID
					  pdfName = res.value.pNAME
					 else
					 	return $SSCOMMON.Utils.sendJSON( ctxOut, this,
							web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
					 end
					 WFName = compound.pName
				else
					fileName = Str.Replace (fileName, '.pdf', "_"+Str.ValueToString(count)+".pdf")
					 res = $KPOFIN.Utils.CreateNode( prgCtx, ParentCompound, fileName, fileInfo )
					 if (res.ok)
					 	pdfID = res.value.pID
					  	pdfName = res.value.pNAME
					 else
					 	return $SSCOMMON.Utils.sendJSON( ctxOut, this,
							web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
					 end
					 WFName = compound.pName+"_(" + Str.ValueToString(count) +")"
				end
			
			end
			
			result = $WAREHOUSEDOCS.Utils.InitiateMRRWF( prgCtx, mapObj, compound, r.MRRType, WFName, pdfID, pdfName)
			
			if( !result.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( result ) )
			end
			
			//TEM fix category
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, 
					web.ToJSON( assoc{	"ok" : true, 
										"node":assoc{"id":ParentCompound, 
										"url":  .Url()+"?func=ll&objId="+Str.ValueToString(ParentCompound)+"&objAction=browse&viewType=1", "status": "OK" }} ) )
		else
			
			//get Compound template ID
			
			currentYearInt = Date.Year(currentYear)
			res = $SSCOMMON.Utils.checkingSettingsAttribute(settings, "MRRCompTmpDirID")
			if !(res.ok)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status":  res.errMsg } ) )
			end 
			tempID = settings.MRRCompTmpDirID //dbresults.data[1].DataID
			
			//get Folders with MRR compounds by year
			
			assoc yearData = .getYearMRRFolder( prgCtx, settings.MRRCompoundID, Str.ValueToString( currentYearInt ) )
			if( !yearData.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": [WAREHOUSEDOCS_ERRMSG.CouldNotGetYearFolder] } ) )
			end
			parentNodeID = yearData.node.pID
			
			String nodeName = namePart
			
			res = $SSCOMMON.Utils.CreateCompoundDoc(prgCtx,tempID,parentNodeID,nodeName)
			if !res.ok
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
			
			end
			//generate seqNumber
			recarray attrs = RecArray.Create( { "Key", "ID", "Value" } )
			RecArray.AddRecord( attrs, { 1, -1, "MRR" } )
			dynamic seqNumber
			
			assoc ret = $TLDOCNUMBERING.Utils.GenerateSequenceNumberAndSave( 
				prgCtx,
				-1, 
				settings.FinanceMRRCategoryID,
				res.nodeId, 
				attrs,
				0,
				false,
				settings.FinanceMRRCategoryID_OLD )
			if ( ret.ok )
				seqNumber = ret.NewSeqNo
			else
				 return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": ret.errMsg } ) )
			end
			
			dynamic rawSeq = seqNumber
			seqNumber = .validateSeq(seqNumber, "integer")
			String fileNameNoPdf = Str.replaceAll(fileName, ".pdf", "")
			nodeName = "MRR-" + seqNumber + " " + fileNameNoPdf + ' ' + r.MRRType
			Object llNode = $LLIApi.LLNodeSubsystem.GetItem( res.node.pSubtype )
			llnode.NodeRename( res.node, nodeName )
			compound = res.node
			assoc compaundNodeData = llnode.NodeCategoriesGet( res.node )
			if( compaundNodeData.ok )
				
				$SSCOMMON.Utils.SetAttrValue(
								compaundNodeData.attrData,
								settings.FinanceMRRCategoryID,
								settings.SequenceNumberAttributeID,
								( Type( rawSeq ) == StringType) ? Str.StringToInteger( rawSeq ) : rawSeq )
				llnode.NodeCategoriesUpdate( res.node, compaundNodeData.attrData )
			end
			
			newDirectCompound = res.node
			ParentCompound = newDirectCompound.pID
			
			res = $KPOFIN.Utils.CreateNode( prgCtx, newDirectCompound, fileInfo.file_filename, fileInfo )
			
			if !res.ok
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "status": [WAREHOUSEDOCS_ERRMSG.PdfDocCreationError] + " : " +  res.errMsg  } ) )
			
			end
			
			//TEM 09.04.2023 added for WF parameters
			pdfID = res.value.pID
			pdfName = res.value.pNAME
			
			WFName = nodeName
			//result = $WAREHOUSEDOCS.Utils.InitiateMRRWF( prgCtx, mapObj, compound, r.MRRType, WFName )
			result = $WAREHOUSEDOCS.Utils.InitiateMRRWF( prgCtx, mapObj, compound, r.MRRType, WFName, pdfID, pdfName)
			
			if( !result.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( result ) )
			end
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, 
					web.ToJSON( assoc{	"ok" : true, 
										"node":assoc{"id":ParentCompound, 
										"url":  .Url()+"?func=ll&objId="+Str.ValueToString(ParentCompound)+"&objAction=browse&viewType=1", "status": "OK" }} ) )
		end
	end
	
	function assoc getYearMRRFolder( object prgCtx, integer parentID, string strYear )
		
		string sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, strYear )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return res
		end
		dynamic yearFolder
		if( length( res.data ) > 0 )
			yearFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
			if( isError( yearFolder ) )
				string err = Error.ErrorToString( yearFolder )
				return assoc{ "ok" : false, "status" : err }
			end
			return assoc{ "ok" : true, "status" : "", "node":yearFolder }
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID )
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem( 0 )
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, strYear, allocInfo, undefined )
		
		if ( !res.ok )
			return assoc{ "ok" : false, "status" : [WAREHOUSEDOCS_ERRMSG.NodeSaveError] + " : " + Str.String( res.errMsg )  }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "status" : [WAREHOUSEDOCS_ERRMSG.NodeSaveError] + " : " + Str.String( res.errMsg ) }
		end
		return assoc{ "ok" : true, "status" : "", "node":newNode }
	end
	
	function assoc DeleteOperations ( object prgCtx, Dynamic node )
			dynamic rec, dbresults
			DAPINODE compound
			string query = "select d.RightID from DTreeACL d  where d.DataID = " +Str.ValueToString(node)+ "  and d.ACLType = 0"
			
			dbresults = $SSCOMMON.Utils.execSQL( prgCtx, this, query )
			if !dbResults.ok 
				return  assoc{ "ok":false}
			end
			compound = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node )
			Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( compound.pSubtype )
			
			for rec in dbresults.data
				llnode.NodeRightDelete( compound, rec.RightID)
			end
		return assoc{ "ok":true}
	end
	
	function  validateSeq ( Dynamic _arg, String _type )
			Dynamic checkLength
			Dynamic argument = Str.ValueToString(_arg)
			Integer targetLength = 6
			if _type == "string"
				 checkLength = Length(_arg)
				while checkLength < targetLength
					_arg = "0"+ _arg
					checkLength = Length(_arg)
				end
			else
				checkLength = Length(argument)
				while checkLength < targetLength
					argument = "0"+ argument
					checkLength = Length(argument)
				end
				_arg = argument
			end
			//Dynamic test = Str.StringToInteger(argument)
		return _arg
	end
end
