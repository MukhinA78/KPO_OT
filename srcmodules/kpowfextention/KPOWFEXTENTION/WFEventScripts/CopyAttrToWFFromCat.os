package KPOWFEXTENTION::WFEventScripts

public object CopyAttrToWFFromCat inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_CopyAttrToWFFromCat = 'KPO: Copying the mapped attributes'
	override	Boolean	fEnabled = true
	
	public Script KPO_CopyAttrToWFFromCat
		function assoc KPO_CopyAttrToWFFromCat( \ 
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
			Dynamic Rec, workRecord, attrData, catList, attr, cat, values, result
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
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			end
			
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			
			if isUndefined( mainNode ) or isError ( mainNode )
				return assoc{"ok":false, "errMsg":"Can't get mainDoc node: " + Str.String( mainNode ) }
			end 
			
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( PrgCtx, mainNode, TRUE )
			Dynamic		workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work ),
						workInfo = wapiCtx.LoadWorkStatus( workID, subWorkID )
			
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
										
										attrData.Content.RootSet.ValueTemplate.Values[ 1 ].( attr.MapData.Data ).Values = values.( key ).Values[1].( attr.AttrID ).Values 
									end
								end
							end
						end
					end
				end
			end
			
			$WFMain.WAPIPkg.SetWorkDataPackage( work, workRecord.TYPE, 3, attrData )
			result = $WFMain.WAPIPkg.SaveWork( prgCtx, workInfo[ 1 ][ 1 ], workData, work )	
			echo( result )
			return assoc{"ok":true}
		end
	endscript
end
