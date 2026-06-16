package PAWDATTRIBUTES::WebAttribute

public object AttrSet inherits WEBATTRIBUTE::WebAttribute::Set
	override	String	fAttrPainterHTML = 'attrs/pawdattrpainterset.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattrrtset.html'
	override	Boolean	fEnabled = true	
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		childDefAssoc, childValAssoc, entryAssoc, result, rtnval
		Dynamic		value
		Integer		i, j, k
		Object		llAttr, webAttr,
					llAttributeSubsystem = $LLIApi.LLAttributeSubsystem,
					webAttributeSubsystem = $WebAttribute.WebAttributeSubsystem
		String		childFieldName, errMsg, displayPath,
					path = response.data.AttrAssoc.fAttrChangePrefix
		Boolean		ok = true
		
		if ( Length( path ) == 0 )
			
			path = defAssoc.DisplayName + "[%1]"
		else
			
			path = Str.Format( "%1.%2[%%1]", path, defAssoc.DisplayName )
		end
		
		//	Walk the tree.  By row, by child, and then by child's values.
		
		for i = 1 to Length( valueAssoc.Values )
			
			displayPath = Str.Format( path, i )
			
			//	Looking at a row of a set.
			
			entryAssoc = valueAssoc.Values[ i ]
			
			for j = 1 to Length( defAssoc.Children )
				
				//	Looking at a child.
				
				childDefAssoc = defAssoc.Children[ j ]
				childValAssoc = entryAssoc.( childDefAssoc.ID )
				if( isDefined(ChildValAssoc) )
					llAttr = llAttributeSubsystem.GetItem( childDefAssoc.Type )
					webAttr = webAttributeSubsystem.GetItem( childDefAssoc.Type )
					
					if llAttr.fContainer
						
						response.data.AttrAssoc.fAttrChangePrefix = displayPath
						
						result = webAttr.GetValueFromRequest( \
															prgCtx, \
															request, \
															response, \
															childDefAssoc, \
															fieldName, \
															childValAssoc )
															
						if !result.OK
							ok = false
							rtnval = result
							break
						end
					else
						if !( IsFeature( childDefAssoc, "ReadOnly" ) && childDefAssoc.ReadOnly )
							
							for k = 1 to Length( ChildValAssoc.Values )
								
								//	Looking at a child value.
								
								if defAssoc.ID == 1
									childFieldName = Str.Format( '%1_%2_%3', fieldName, childDefAssoc.ID, k )
								else
									childFieldName = Str.Format( '%1_%2_%3_%4_%5', fieldName, defAssoc.ID, i, childDefAssoc.ID, k )
								end
								
								result = webAttr.GetValueFromRequest( \
																prgCtx, \
																request, \
																response, \
																childDefAssoc, \
																childFieldName, \
																ChildValAssoc )
								
								if !result.OK
									ok = false
									rtnval = result
									break
								elseif IsUndefined( result.noChange )
									value = result.Value
									
									result = llAttr.ValueSet( \
														prgCtx, \
														childDefAssoc, \
														ChildValAssoc, \
														value, \
														k )
									
									if !result.OK
										ok = FALSE
										rtnval = result
										break
									else
										
										if ( IsDefined( result.change ) )
											
											result.change[ 1 ] = Str.Format( "%1.%2", displayPath, result.change[ 1 ] )
											if isFeature( response.data, "AttrKey" )
												result.change[ 4 ] = response.data.AttrKey[ 1 ]
											end
											RecArray.addRecord( response.data.AttrAssoc.fValueChanges, result.change )
										end
									end
								end
							end
						end
					end
				end
				
				if !ok
					break
				end
			end
			
			if !ok
				break
			end
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.Value = undefined
		end
		
		return rtnval
	end
end