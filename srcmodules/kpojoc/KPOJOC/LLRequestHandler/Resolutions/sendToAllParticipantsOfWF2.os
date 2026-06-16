package KPOJOC::LLRequestHandler::Resolutions

public object sendToAllParticipantsOfWF2 inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	
	override List fPrototype =\
			{\
				{ "nodeID", IntegerType, "Original ID", FALSE }, \
				{ "WF", StringType, "WF type", FALSE } \
			}
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
			Object		prgCtx	= .PrgSession()
			assoc ret = assoc{ "ok" : true }
			integer nodeID = r.nodeID
			if( !isDefined( nodeID ) )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(assoc{ "ok" : false, "errMsg":"Request contain incorrect parameter 'objID'" }) )
			end
			
			assoc settings, stepsData
			dynamic task, DmapData
			if( r.WF == "joc" )
				settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
				stepsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, settings.resolutionMapID )
				DmapData = $WebWFP.WFPkg.LoadMap( prgCtx, settings.resolutionMapID )
			end
			if( r.WF == "ConCom" )
				settings	=	$KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
				stepsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, settings.ConComMapID )
				DmapData = $WebWFP.WFPkg.LoadMap( prgCtx, settings.ConComMapID )
			end
			if( r.WF == "OpCom" )
				settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
				stepsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID( prgCtx, settings.OpComMapID )
				DmapData = $WebWFP.WFPkg.LoadMap( prgCtx, settings.OpComMapID )
			end
			
			list eMailsList
			for task in DmapData.mapInfo.Tasks 
				if( task.PERFORMERID )
					
					assoc emailData = $kpowfextention.WFUtils.getStepPerformerEmailByID( prgCtx, task.PERFORMERID )
					if( emailData.ok )
						eMailsList = list.setAdd( eMailsList,  emailData.data )
					end
				end
			end
			dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
			if( isError( node ) )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(assoc{ "ok" : false, "errMsg":error.errorToString( node ) } ) )
			end
			DAPINODE parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID)
			
			//cc
			//Dynamic packData = $KPOJOC.WFUtils.GetWorkPackages(prgCtx, WorkID, SubWorkID, TaskID)
			List cc = {}
			//if packData.ok
			cc = $KPOJOC.WFUtils.GetCC(DmapData.mapInfo.WORK_PACKAGES)
			//end
			string titleTemplate, messageBody
			if( r.WF == "joc" )
				titleTemplate	=	"Signed JOC Resolution: %1"
				messageBody =	"Dear all,<br><br>" + \
								"Please find attached a copy of the fully executed JOC Resolution on %1. <br><br>" + \
								"Kind regards,<br>" + \
								"JOC Secretariat"
			end
			if( r.WF == "ConCom" )
				titleTemplate	=	"Signed ConCom approval: %1"
				messageBody =	"Dear all,<br><br>" + \
								"Please find attached a copy of the fully approved ConCom Approval on %1. <br><br>" + \
								"Kind regards,<br>" + \
								"Corporate Governance Controller"
			end
			if( r.WF == "OpCom" )
				titleTemplate	=	"Signed OpCom approval: %1"
				messageBody =	"Dear all,<br><br>" + \
								"Please find attached a copy of the fully approved OpCom Approval on %1. <br><br>" + \
								"Kind regards,<br>" + \
								"Corporate Governance Controller"
			end
			ret = $KPOJOC.ResolutionsUtils.sendToAllParticipantsWF( prgCtx, nodeID, stepsData, eMailsList, parent.pName, cc, titleTemplate, messageBody  )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(ret) )
		end

end
