package KPOJOC::LLRequestHandler::Resolutions

public object addAttachment2 inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	
	override List fPrototype =\
			{\
				{ "type", StringType, "Type", FALSE}, \
				{ "objID", IntegerType, "Original ID", FALSE } \	
			}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
			Object		prgCtx	= .PrgSession()
			Assoc res = Assoc.CreateAssoc()
			Assoc retVal = Assoc.CreateAssoc()
			//default values
			retVal.ok = false
			retVal.img = '<img class="objectIcon" src="/img/webdoc/delelec.gif">'
			retVal.name = "[ " + [KPOJOC.DocumentIsNotCreated] + " ]"
			retVal.status = ""
			
			if !(IsFeature(r, "fileSelect") && IsDefined(r.fileSelect) && Length(r.fileSelect) > 0)
				retVal.status = [KPOJOC.FileNotUploadToServer]
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
			end
			
			string mimeType = $KPOJOC.ResolutionsUtils.getMimeTypeByFileName( r.fileSelect_filename )
			Assoc fileInfo = Assoc{	'fileSelect' : r.fileSelect,\
									'fileSelect_content_type' : mimeType, \
									'fileSelect_filelength' : r.fileSelect_filelength, \
									'fileSelect_filename' : r.fileSelect_filename }
	
			DAPINODE node = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													.fArgs.objID )
													
			if IsError( node ) || IsUndefined( node )
				retVal.status = [KPOJOC.OriginalNotFound] + Str.String( node )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
			end
			
			assoc settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
			if!( settings.mainResolutionFolderID > 0 &&
			settings.executedAttachClassification > 0 &&
			settings.draftAttachClassification > 0 &&
			settings.classificationAllowingAddingAttachments > 0  )
				retVal.status = [KPOJOC.ResolutionsSettingsWasWotFill]
				retVal.ok = false
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			
			assoc attachRes 
			switch r.type
				case 'draft'
					attachRes = $KPOJOC.ResolutionsUtils.getDraftAttachFolderID( prgCtx, settings, .fArgs.objID )
				end
				case 'executed'
					attachRes = $KPOJOC.ResolutionsUtils.getExecutedAttachFolderID( prgCtx, settings, .fArgs.objID )
				end
				case 'drmaterial'
					attachRes = $KPOJOC.ResolutionsUtils.getSupportingMaterialsFolderID( prgCtx, settings, .fArgs.objID )
				end
			end
			if( !attachRes.ok )
				retVal.status = attachRes.errMsg
				retVal.ok = false
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			
			integer AttachFolderID = attachRes.data
			//******* <<< >>> *******\\					
			res = $KPOJOC.ResolutionsUtils.CreateAttachment(prgCtx, node, AttachFolderID, .fArgs.type, fileInfo)
								
			if res.ok
				// get the WebNode so we can retrieve the image
				DAPINODE attachNode  = res.value
				Object		wNode = $WebNode.WebNodes.GetItem( attachNode.pSubType )
				Record		nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( attachNode )
				String		subtypeImage = wNode.IMG( nodeRec )
				retVal.img = subtypeImage
				retVal.name = \
					"<a href='/OTCS/cs.exe?func=ll&objaction=overview&objid=" + 
					Str.String(attachNode.pID) + "'>" + 
					attachNode.pNAME + "</a>"
				retVal.status = "OK"
				retVal.ok = true
			else
				retVal.status = res.errMsg
			end
				
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
		end

end
