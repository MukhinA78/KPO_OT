package WAREHOUSEDOCS::WFEventScripts

public Object CopyAttrToCatFromWF_WH inherits WAREHOUSEDOCS::WFEventScripts::EventScripts

	override	Boolean	fEnabled = true
	public		String	fKPO_CopyAttrToCatFromWF_WH = 'KPO : WAREHOUSE : MRR : Copy mapped attributes (wf to cat)'
	
	public Script KPO_CopyAttrToCatFromWF_WH
		function assoc KPO_CopyAttrToCatFromWF_WH( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession(),
					dapiCtx	= prgCtx.DSession()
			Dynamic Rec, workRecord, attrData, catList, attr, cat, values, result//, pkg
			Integer mainDocID
			Assoc res = Assoc.CreateAssoc()
			
			// get compound
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.pdfID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.pdfID
			end
			
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			
			if isUndefined( mainNode ) or isError ( mainNode )
				return assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetMainDocNode] + " : " + Str.String( mainNode ) }
			end 
			
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( PrgCtx, mainNode, TRUE )
			Dynamic		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
						//,workInfo = wapiCtx.LoadWorkStatus( workID, subWorkID )
			
			//mapping from itemHandler
			Rec = currentTaskInfo[1].SubWorkTask_UserData.DMTData
			for catList in Rec
				if isDefined(catList)
					catList = catList.catList
				end
			end
			
			//get values from Category for Node
			
			values = res.attrData.fData
			
			//Updating the attributes that are in the step mapping
			if !IsError( workData )
				for workRecord in workData
					if !( workRecord.TYPE && workRecord.SUBTYPE == 3 )
						continue
					end
					attrData = workRecord.UserData
					//pkg = workRecord
					if !IsDefined( attrData )
						continue
					end
					dynamic key
					for cat in catList
						for key in Assoc.Keys( values )
							if( key[ 1 ] == cat.CatID )
								for attr in cat.AttributeList
									
									if(	isDefined( values ) \
										&& isFeature( values, key ) && isDefined ( values.( key ) ) \
										&& isDefined( values.( key ).Values && length( values.( key ).Values ) > 0 ) \
										&& isDefined( values.( key ).Values[1].( attr.AttrID ) ) \
										&& isDefined( values.( key ).Values[1].( attr.AttrID ).Values ) )
										
										//attrData.Content.RootSet.ValueTemplate.Values[ 1 ].( attr.MapData.Data ).Values = values.( key ).Values[1].( attr.AttrID ).Values
										result = $ADNSERVICE.Utils.UpdateCategoryByID(
											prgCtx,
											mainNode.pID,
											mainNode.pVersionNum,
											cat.CatID,
											attr.AttrID,
											attrData.Content.RootSet.ValueTemplate.Values[ 1 ].( attr.MapData.Data ).Values[1] )
											
										if( !result.ok )
											return result
										end
									end
								end
							end
						end
					end
				end
			end
			
			/*$WFMain.WAPIPkg.SetWorkDataPackage( work, workRecord.TYPE, 3, attrData )
			result = $WFMain.WAPIPkg.SaveWork( prgCtx, workInfo[ 1 ][ 1 ], workData, work )*/
			
			echo( result )
			return assoc{"ok":true}
		end
	endscript

end
