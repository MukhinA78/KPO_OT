package PAWDATTRIBUTES::NodeCallbacks::FillClassificationPathAttr

public object FillClassioficationPathAttr inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 31066} // Document, Binder
	/*
		Filling the attribute (Classification path)
	*/
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		retVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = true
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		if( isFeature( createInfo.request, 'categoryFrame' ) && isDefined( createInfo.request.categoryFrame ) )
			if( isFeature( createInfo, 'request' ) && isFeature( createInfo.request, 'Document1Create' ) )
				
				Assoc Document1Create = createInfo.request.Document1Create
				List ClassificationsNodes = $doctemplates.Util.CalcClassifications (prgCtx, 
												Document1Create.parentid, 
												createInfo.request.objType, 
												Document1Create.templateid, 
												Document1Create.classid, 
												undefined)
				
				Assoc attrData = createInfo.request.categoryFrame.fData
				Assoc attrDataDefinitions = createInfo.request.categoryFrame.fDefinitions
				
				List catKeys = Assoc.Keys( attrData )
				Dynamic key, child
				
				for key in catKeys
					integer k = 1
					for child in attrDataDefinitions.( key ).Children
						if( child.Type == 652 )
							Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
							Assoc nodeData = llnode.NodeCategoriesGet( node )
							if( nodeData.OK )
								integer i
								list assignClass
								for( i = 1; i<=Length( ClassificationsNodes ); i+=1 )
									assignClass = list.setAdd( assignClass, ClassificationsNodes[i].pID )
								end
								String v
								if( isFeature( nodeData.AttrData.fDefinitions, key ) )
									v = $PAWDATTRIBUTES.Utils.getDisplayDataForAttrClassPath( prgCtx, node, nodeData.AttrData.fDefinitions.( key ).Children[k], assignClass  )
									if( v )
										nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {v}
										llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
									end
								else
									v = $PAWDATTRIBUTES.Utils.getDisplayDataForAttrClassPath( prgCtx, node, createInfo.request.categoryFrame.fDefinitions.( key ).Children[k], assignClass  )
									if( v )
										createInfo.request.categoryFrame.fData.( key ).Values[1].( child.ID ).Values = {v}
									end
								end
							end
						end
						k+=1
					end
				end
			end
		end
		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.apiError = apiError
		return retVal
	end
end