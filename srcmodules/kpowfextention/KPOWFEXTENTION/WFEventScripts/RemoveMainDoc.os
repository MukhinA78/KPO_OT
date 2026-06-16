package KPOWFEXTENTION::WFEventScripts

public Object RemoveMainDoc inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_RemoveMainDoc = 'KPO : Remove main document'
	override	Boolean	fEnabled = true
	public 		String fAdditionalParams
	
	public Script KPO_RemoveMainDoc
		function assoc KPO_RemoveMainDoc( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			//Object	wapiCtx = prgCtx.WSession()
			
			//integer mainDocID = work.pCUSTOMDATA.wfinitiation.DocId
		
			String sqlStr = "select NodeID from KPO_InitiateWF_Data where WorkID=%1"
			sqlStr = str.format( sqlStr, workID )
			assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok && length( res.data ) > 0 && res.data[1].NodeID > 0 )
				dapinode mainDoc = DAPI.getNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].NodeID )
				if( mainDoc && isNotError( mainDoc ) )				
					object llnode
					
					//save node path
					res = $LLIAPI.LLNode.NodePath( mainDoc )
					if ( res.OK )
						String mainNodePath = res.Path
						if length(mainNodePath) > 0
							sqlStr = Str.Format("select AdditionalInfo from KPO_InitiateWF_Data WHERE WorkID = %1", workID)
							res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
							if( !res.ok )
								//return assoc{"ok":true,"errMsg":""}
								//return assoc{"ok":false, "errMsg":"CB RemoveMainDoc : AdditionalInfo: " + res.errMsg }
							else
								
								Assoc AdditionalInfo = IsDefined(res.data[1].AdditionalInfo) ? Str.StringToValue(res.data[1].AdditionalInfo) :  assoc{}
									
								AdditionalInfo.Main_document_path = mainNodePath
								
								sqlStr = "UPDATE KPO_InitiateWF_Data SET AdditionalInfo = :A1 WHERE WorkID = :A2"
								res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, false, {Str.ValueToString(AdditionalInfo), workID} )
								if( !res.ok )
									//return assoc{"ok":true,"errMsg":""}
									//return assoc{"ok":false, "errMsg":"CB RemoveMainDoc : AdditionalInfo: " + res.errMsg }
								end
							end
						end
					end
					
					if .fAdditionalParams == 'AndParent'
						dapinode parNode = DAPI.GetNodeByID(  prgCtx.DSession().fSession, DAPI.BY_DATAID, mainDoc.pParentID )
						if( parNode && isNotError( parNode ) )
							llnode = $LLIAPI.LLNodeSubsystem.GetItem( parNode.pSubType )
							llnode.NodeDelete( parNode )
						else
							//return assoc{"ok":false, "errMsg":Str.Format("CB RemoveMainDoc : Can't remove main document parent : %1", parNode)}			
						end
					else
						llnode = $LLIAPI.LLNodeSubsystem.GetItem( mainDoc.pSubType )
						llnode.NodeDelete( mainDoc )
					end
				else
					//return assoc{"ok":false, "errMsg":Str.Format("CB RemoveMainDoc : Can't remove main document : %1", mainDoc)}		
				end			
			end		
			return assoc{"ok":true,"errMsg":""}
		end
	endscript
end
