package KPOJOC::WFEventScripts

public object RenameResolution inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_RenameResolution = 'KPO: Rename resolution before archive'
	override	Boolean	fEnabled = true
	
	public Script KPO_RenameResolution
		function assoc KPO_RenameResolution( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			Object	dapiCtx	= prgCtx.DSession()
			
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \ 
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			Integer mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainNode ) or isError ( mainNode )
				return assoc{"ok":false, "errMsg":"Can't get mainDoc node: " + Str.String( mainNode ) }                             
			end 
			Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( mainNode.pSubtype )
			Assoc	nodeData = llnode.NodeCategoriesGet( mainNode )
			
			if( !nodeData.ok )
		 		return assoc{"ok":true}
		 	end
		 	
		 	assoc settings = $Kpojoc.ResolutionsUtils.getResolutionsSettings( prgCtx )
		 	Dynamic child, cat, attrData = nodeData.attrData
		 	List	categories = Assoc.keys( attrData.fDefinitions )
		 	string  resolutionNumber = ''
		 	dynamic catID = settings.resolutionNumberCategory
		 	if( Type( catID ) == StringType )
		 		catID = str.stringToValue( catID )
		 	end
		 	dynamic attrID = settings.resolutionNumberAttr
		 	if( Type( attrID ) == StringType )
		 		attrID = str.stringToValue( attrID )
		 	end
		 	for cat in categories
				if( Isdefined(cat) and cat[1] == catID )
					for child in attrData.fDefinitions.( cat ).children
						if( child.ID == attrID )
							resolutionNumber = attrData.fData.( cat ).values[1].( child.ID ).Values[1]
							break
						end
					end
					break;			
				end
			end
			
			if( resolutionNumber == '' )
				return assoc{"ok":true}
			end
			
			integer i = 1
			string resolutionName = mainNode.pName
			list nameparts = str.elements( resolutionName, '.' )
			if( length( resolutionName ) > 1)
				resolutionName = ''
				for( i = 1; i <= length( nameparts ); i+=1 )
					if( i!= 1 )
						resolutionName += '.'
					end
					resolutionName += nameparts[ i ]
					if( i == length( nameparts ) - 1 )
						resolutionName += str.format( "(%1)", resolutionNumber )
					end 
				end
			else
				resolutionName += str.format( "(%1)", resolutionNumber )
			end
			
			Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, mainNode.pID )
			Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, mainNode.pID )			
			if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
				
				Assoc newNames
				dynamic l
				for l in Assoc.Keys( multilingualName.names )
					newNames.( l ) = resolutionName
			    end
			    
			    llnode.NodeRename( mainNode, resolutionName ) 
			else
			
				llnode.NodeRename( mainNode, resolutionName )
			end
			
			return assoc{"ok":true}
		end
	endscript
end
