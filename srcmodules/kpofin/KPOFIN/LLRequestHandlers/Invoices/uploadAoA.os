package KPOFIN::LLRequestHandlers::Invoices

public object uploadAoA inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		String sessionID = IsFeature(r, "sessionID") ? r.sessionID : Undefined
		
		Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			retVal.status = [KPOFIN_ERRORS.FileNotUploadToServer]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		Assoc esfParseRes = $KPOFIN.PDFUtils.readESFNumber(r.file)
		if (!esfParseRes.ok)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(Assoc{"ok":false, "status":esfParseRes.errMsg, "errMsg":esfParseRes.errMsg }))
		end
		
		String esfNumber = esfParseRes.data 
		
		String fileName = IsFeature(r, "RegNum") ? r.RegNum + ".pdf" : esfNumber + ".pdf" //r.file_filename
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : fileName }
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													settings.invRegistratorsParentID )
		
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.status = [KPOFIN_ERRORS.InvParentNotFound] + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) );
		end
		
		assoc newInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, parentNode.pID, settings, "New Invoice" )
		if( !newInvoiceFolderData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( newInvoiceFolderData ) )
		end
		
		String nodeName = fileName
		//******* <<< Only create node  >>> *******
		string parentInvoiceName = IsFeature(r, "RegNum") ? r.RegNum : esfNumber //Str.Elements(r.file_filename, '.')[1]
		// check exist already uploaded invoices by RegNum
		assoc invIsExist = $KPOFIN.Utils.checkExistInvoice( prgCtx, settings, parentInvoiceName ) 
		if( invIsExist.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status" : invIsExist.errMsg } ) )
		end
		assoc invoiceParent = $KPOFIN.Utils.getParentInvoice( prgCtx, newInvoiceFolderData.node, parentInvoiceName, settings )
		if( !invoiceParent.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( invoiceParent ) )
		end
		Assoc res = $KPOFIN.Utils.CreateNode( prgCtx, invoiceParent.node, nodeName, fileInfo )
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		
		DAPINODE newNode = res.value
			
		//String registrationNumber = Str.Catenate(Str.Elements(nodeName, ".")[:-2]) //trim .pdf
		String registrationNumber = Str.Trim(nodeName)[:-5] //trim .pdf
		
		String url = $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())
		
		
		Assoc invInfo = assoc{	"invDataID":newNode.pID,
								"sessionID":sessionID,
								"status":0,
								"registrationNumber":registrationNumber,
								"errMsg":"Uploaded, not processed",
								"invUploadDate":Date.Now(),
								"url":url }
		
		//******* <<< Insert info to DB  >>> *******
		res = $KPOFIN.Utils.AoAInfoToDB( prgCtx, invInfo )
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { settings.FinanceInvoicesClassificationID }, { 199, 196 } )
		
		if !res.ok
			retVal.ok = false
			retVal.status = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		retVal.ok = true
		retVal.status = [KPOFIN.UploadedNotProcessed]
		retVal.data = invInfo
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )

	end

end
