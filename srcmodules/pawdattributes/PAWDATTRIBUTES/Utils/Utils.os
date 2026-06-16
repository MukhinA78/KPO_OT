package PAWDATTRIBUTES::Utils

public object Utils inherits PAWDATTRIBUTES::PAWDAttributesRoot
	
	function Void GetNodeVersTst()
		Object		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		Dynamic		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, 8771304 )
		Dynamic version = DAPI.GetVersion( node, node.pVERSIONNUM)
		String versionStr = Str.Format( "%1.%2", version.pVerMajor, version.pVerMinor )
		echo( versionStr )
	end
	
	function List BetterStrElements( String s, String breakon )
		
		List		retval
		Dynamic 	value
		List 		elements
		Integer		position
		String		temp
			
		Integer		lenBreakOn = Length( breakon )
	
			
		if ( lenBreakOn == 1 )
				
			elements = Str.Elements( s, breakon )
				
			for value in elements
					
				value = Str.Trim( value )
					
				if ( Length( value ) > 0 )
						
					retval += { value }
				end
			end
		else
	
			position = Str.Locate( s, breakon )
		
			while ( IsDefined( position ) )
			
				temp = Str.Trim( s[ : position - 1 ] )
			
				if ( Length( temp ) > 0 )
						
					// Accumulate only non-empty strings
					retval = { @retval, temp }		
				end	
			
				// Advance String s		
				s = s[ position + lenBreakOn : ]
				position = Str.Locate( s, breakon )
			end
				
			temp = Str.Trim( s ) 
				
			if ( Length( temp ) > 0 )
					
				// Accumlate final string
				retval = { @retval, temp }
			end
		end
			
		return retval
	end

	function Assoc GetSAPTableData(  Object prgCtx, dynamic r, boolean isTest = false )
		
		Boolean		go	= false
		Assoc		attrFromCache, ret = Assoc{"ok":false, "errMsg":"", "data": Undefined }
		Dynamic		inputValue, wsNode, webWSNode, 
					llWSnode, attrWSData, nodeWSData,
					attr, defineWSDocCategories, 
					wsCat, SAPData, dataFromCache
		if( IsDefined( r.RFCInputAttributeValue ) && Type( r.RFCInputAttributeValue ) == StringType )
			r.RFCInputAttributeValue = Str.ValueToString(  r.RFCInputAttributeValue )
		end
		if( IsDefined( r.RFCInputCategoryValue ) && Type( r.RFCInputCategoryValue ) == StringType )
			r.RFCInputCategoryValue = Str.ValueToString(  r.RFCInputCategoryValue )
		end
		if( isTest == false )
			if( IsDefined( r.objID ) )
				if( IsDefined( r.SAPSystemID ) )
					if( IsDefined( r.RFCName ) )
						if( IsDefined( r.RFCOutputParam ) )
							if( IsDefined( r.RFCInputParam ) )
								if( IsDefined( r.RFCInputAttributeValue ) )
									if( IsDefined( r.RFCInputCategoryValue ) )
										go = true
									else
										ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCInputCategoryValue", "data": Undefined }
									end
								else
									ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCInputAttributeValue", "data": Undefined }
								end
							else
								ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCInputParam", "data": Undefined }
							end
						else
							ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCOutputParam", "data": Undefined }
						end
					else
						ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCName", "data": Undefined }
					end
				else
					ret = Assoc{"ok":false, "errMsg":"The request is missing the SAPSystemID", "data": Undefined }
				end
			else
				ret = Assoc{"ok":false, "errMsg":"The request is missing the objID", "data": Undefined }
			end
			if( go && r.locationCurrentObj && IsFeature( r, 'LinkAttrInCurCat' ) && r.LinkAttrInCurCat )
				
				String cVal = ( IsFeature( r, 'linkVal' ) && r.linkVal )?r.linkVal:''
				SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams( 
					prgCtx,
					r.SAPSystemID,
					"",
					r.RFCName,
					Assoc{ r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": cVal } }
					,r.RFCOutputParam 
				)
				if( SAPData.ok )
					ret = Assoc{ "ok":true, "errMsg": "", "data": SAPData.SAPReturn }
				else
					ret = Assoc{ "ok":false, "errMsg": SAPData.errMsg, "data": Undefined }
				end
			else	
				if( go && r.locationCurrentObj && IsFeature( r, 'cacheID' ) && r.cacheID > 0 )
					
					dataFromCache = $LLIApi.CacheUtil.Load( prgCtx, r.cacheID )
					if( dataFromCache.ok )
						attrFromCache = dataFromCache.objectValue.categoryFrame.fData
						List aKeys = Assoc.Keys( attrFromCache )
						Dynamic aKey, neededCat 
						for aKey in aKeys
							if( aKey[1] == r.RFCInputCategoryValue )
								neededCat = aKey
								break
							end
						end
						if( IsFeature( attrFromCache, neededCat) )
							inputValue = Str.String( attrFromCache.( neededCat ).Values[1].( r.RFCInputAttributeValue ).Values[1] )
							SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams( 
								prgCtx, 
								r.SAPSystemID,
								"",
								r.RFCName,
								Assoc{ r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": inputValue } }
								,r.RFCOutputParam 
							)
							if( SAPData.ok )
								ret = Assoc{"ok":true, "errMsg": "", "data": SAPData.SAPReturn }
							else
								ret = Assoc{"ok":false, "errMsg": SAPData.errMsg, "data": Undefined }
							end
						else
							ret = Assoc{"ok":false, "errMsg": "Deeded category is not find", "data": Undefined }
						end
					else
						ret = Assoc{"ok":false, "errMsg": dataFromCache.errMsg, "data": Undefined }
					end
				else
					
					if( go )
						Dynamic		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objID )
						if( IsError( node ))
							node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Str.StringToInteger( r.parentID ) )
						end
						if( IsNotError( node ))
							if( !r.locationCurrentObj )
								Assoc		parentWS = $PAWDATTRIBUTES.Utils.findParentWS( prgCtx, node )
								if( parentWS.ok )
									wsNode = parentWS.data
								else
									ret = Assoc{"ok":false, "errMsg":parentWS.errMsg, "data": Undefined }
									go = false
								end	
							else
								wsNode = node
							end
						else
							ret = Assoc{"ok":false, "errMsg":"Can not get node by objID", "data": Undefined }
							go = false
						end
					end
					if( go )
						webWSNode = $WebNode.WebNodes.GetItem( wsNode.pSubType )
						if( IsNotError( webWSNode ) )
							llWSnode = WebWSNode.LLNode()
							if( IsError( llWSnode ) )
								ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( wsNode.pID ), "data": Assoc.CreateAssoc() }
								go = false
							end
						else
							ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( wsNode.pID ), "data": Assoc.CreateAssoc() }
							go = false
						end
					end
					if( go )
						nodeWSData = llWSnode.NodeCategoriesGet( wsNode )
						if( nodeWSData.OK )
							attrWSData = nodeWSData.AttrData
							defineWSDocCategories  = nodeWSData.AttrData.AttrGroupList()
						else
							ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( wsNode.pID ), "data": Assoc.CreateAssoc(), "version": wsNode.pVERSIONNUM }
							go = false
					 	end
					end
					String emptyAttrAname = ""
					Boolean InputAttrIsFind = false
					if( go )
						for wsCat in defineWSDocCategories
							for attr in attrWSData.fData.( wsCat ).values[1]
								if( wsCat[1] == r.RFCInputCategoryValue )
									if( attr.ID == r.RFCInputAttributeValue )
										inputValue = attrWSData.fData.( wsCat ).values[1].( attr.ID ).Values[1]
										Dynamic dAttr
										for dAttr in attrWSData.fDefinitions.( wsCat ).Children
											if( dAttr.ID == attr.ID )
												emptyAttrAname = attr.DisplayName
											end
										end
										InputAttrIsFind = true
									end
								end
							end
						end
					end
					if( !InputAttrIsFind )
						ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.AttrInputValueNoFillingXLATEMsg] + ( emptyAttrAname )? ( " ( " + emptyAttrAname + " )" ) : "" , "data": Undefined }
						go = false
					end
					if( inputValue )
						if( go )
							SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams( 
								prgCtx, 
								r.SAPSystemID, 
								"", 
								r.RFCName, 
								Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": inputValue }}
								,r.RFCOutputParam 
							)
							if( SAPData.ok )
								ret = Assoc{"ok":true, "errMsg": "", "data": SAPData.SAPReturn }
							else
								ret = Assoc{"ok":false, "errMsg": SAPData.errMsg, "data": Undefined }
							end
						end
					else
						if( !r.locationCurrentObj )
							ret = Assoc{"ok":false, "errMsg": "Can't get Business Workspace contract number for this activity", "data": Undefined }
						else
							ret = Assoc{"ok":false, "errMsg": "Can't get Object contract number for this activity", "data": Undefined }
						end
					end
				end
			end
		else
			
			//RecArray retTestData = Str.StringToValue( "V{<'MANDT','BSTYP','EDOKN','EDOKP','REVNO','ERNAM','ERDAT','ERUHR','FGNAM','FGDAT','FGUHR','OKNAM','OKDAT','OKUHR','RSCOD','TXZ01','EXTNR','CRNAM','NETWR','DIFWR','WAERS','BUDAT','REVOK','STREV','LOEKZ','BANPR','ZZ_KDATB','ZZ_KDATE','ZZ_REF_BANFN','ZZ_WKURS','ZZ_NETWR','ZZ_CON_TYPE','ZZ_ASSIG_NOV','ZZ_ACP','ZZ_VER_KDATB'><'300','F','17/0122','00000','00000000','ISHAND',D/2017/1/27:0:0:0,D/1970/1/1:9:16:22,'OTANOA',D/2017/3/16:0:0:0,D/1970/1/1:16:36:4,'',?,D/1970/1/1:0:0:0,'','','','',G68042.68,G0,'EUR',?,'X','','','02',D/2017/3/13:0:0:0,D/2017/11/20:0:0:0,'',G1.0574,G71948.33,'Operator','NO','',D/2017/3/13:0:0:0>}" )
			
			String		retTestData = "["
			
			retTestData += "{"
			retTestData += """parameter1"":""A100"","
			retTestData += """parameter2"":"""","
			retTestData += """parameter3"":""A300"","
			retTestData += """parameter4"":""A400"","
			retTestData += """parameter5"":""A500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""B100"","
			retTestData += """parameter2"":"""","
			retTestData += """parameter3"":""B300"","
			retTestData += """parameter4"":""B400"","
			retTestData += """parameter5"":""B500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""C100"","
			retTestData += """parameter2"":""C200"","
			retTestData += """parameter3"":""C300"","
			retTestData += """parameter4"":""C400"","
			retTestData += """parameter5"":""C500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""D100"","
			retTestData += """parameter2"":""D200"","
			retTestData += """parameter3"":""D300"","
			retTestData += """parameter4"":""D400"","
			retTestData += """parameter5"":""D500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""E100"","
			retTestData += """parameter2"":""E200"","
			retTestData += """parameter3"":""E300"","
			retTestData += """parameter4"":""E400"","
			retTestData += """parameter5"":""E500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""F100"","
			retTestData += """parameter2"":""F200"","
			retTestData += """parameter3"":""F300"","
			retTestData += """parameter4"":""F400"","
			retTestData += """parameter5"":""F500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""G100"","
			retTestData += """parameter2"":""G200"","
			retTestData += """parameter3"":""G300"","
			retTestData += """parameter4"":""G400"","
			retTestData += """parameter5"":""G500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""Q100"","
			retTestData += """parameter2"":""Q200"","
			retTestData += """parameter3"":""Q300"","
			retTestData += """parameter4"":""Q400"","
			retTestData += """parameter5"":""Q500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""Z100"","
			retTestData += """parameter2"":""Z200"","
			retTestData += """parameter3"":""Z300"","
			retTestData += """parameter4"":""Z400"","
			retTestData += """parameter5"":""Z500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""W100"","
			retTestData += """parameter2"":""W200"","
			retTestData += """parameter3"":""W300"","
			retTestData += """parameter4"":""W400"","
			retTestData += """parameter5"":""W500"","
			retTestData += """p5"":""p500"""
			retTestData += "},"
			retTestData += "{"
			retTestData += """parameter1"":""E100"","
			retTestData += """parameter2"":""E200"","
			retTestData += """parameter3"":""E300"","
			retTestData += """parameter4"":""E400"","
			retTestData += """parameter5"":""E500"","
			retTestData += """p5"":""p500"""
			retTestData += "}"
			
			retTestData += "]"
			
			ret.ok = true
			ret.data = Web.FromJSON( retTestData )
		end
		return ret
	end
	
	function Assoc getValueForSAPAttr( Object prgCtx, dynamic r )
		Boolean		go = false
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		Assoc 		SAPData
		String		fullCachePrefix = r.CachePrefix + "_" + r.SAPSystemID + "_" + r.RFCName
		Dynamic		cache, node, llNode, webNode, nodeData, attrData, defineDocCategories, cat, attr, inputValue
		
		if( IsFeature( r, 'RFCInputAttributeValue' ) && Type( r.RFCInputAttributeValue ) == StringType )
			r.RFCInputAttributeValue = Str.StringToValue( r.RFCInputAttributeValue )
		end
		if( IsFeature( r, 'RFCInputCategoryValue' ) && Type( r.RFCInputCategoryValue ) == StringType )
			r.RFCInputCategoryValue = Str.StringToValue( r.RFCInputCategoryValue )
		end
		if( r.SAPSystemID )
			if( IsDefined( r.objID ) )
				if( r.RFCName )
					if( r.RFCOutputData )
						if( r.RFCInputParam )
							if( IsDefined( r.RFCInputAttributeValue ) )
								if( IsDefined( r.RFCInputCategoryValue ) )
									go = true
								else
									ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCInputCategoryValue", "data": Undefined }
								end
							else
								ret = Assoc{"ok":false, "errMsg":"The request is missing the RFCInputAttributeValue", "data": Undefined }
							end
							/*
							if( r.PassingData )
								if ( Str.StringToValue( r.CacheEnabled ) && r.CachePrefix )
									cache = $LLIAPI.MemcachedUtil.GetValue( prgCtx,	fullCachePrefix )
									if ( cache.ok == true ) && ( cache.found == true )
										SAPData = cache.value
									else 
										SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams( 
										prgCtx, 
										r.SAPSystemID, 
										"", 
										r.RFCName, 
										Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": r.PassingData }, "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" }}
										//,r.RFCOutputParam 
										)
										cache = $LLIAPI.MemcachedUtil.SetValue( prgCtx,	fullCachePrefix, SAPData, 8 )
									end
								else
									SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
										prgCtx, 
										r.SAPSystemID, 
										"", 
										r.RFCName, 
										Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": r.PassingData }, "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" }}
										//r.RFCOutputParam 
										)
								end
								if( SAPData.ok )
									Dynamic	d, RFCOutputData = Web.FromJSON( Web.Unescape( r.RFCOutputData ) )
									String	sep = "</br>"
									String	oValue = ""
									if( RFCOutputData )
										for d in RFCOutputData
											if( d.value && IsFeature( SAPData.SAPreturn, d.value ) )
												oValue += d.prefix + ": " + Str.String(SAPData.SAPreturn.( d.value )) + sep
											end
										end
										ret = Assoc{"ok":true, "SAPreturn":oValue,"errMsg":"" }
									else
										ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCOutputDataInvalidFormatXLATEMsg]}
									end
								else
									ret = Assoc{"ok":false, "errMsg": SAPData.errMsg }
								end
							else
								ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.PassingNotAssignedXLATEMsg]}
							end
							*/
						else
							ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCInputParamNotAssignedXLATEMsg]}
						end
					else
						ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCOutputParamNotAssignedXLATEMsg]}
					end				
				else
					ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCNameNotAssignedXLATEMsg]}
				end
			else
				ret = Assoc{"ok":false, "errMsg":"The request is missing the objID", "data": Undefined }
			end
		else
			ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.SAPSystemIDIsNotAssignedXLATEMsg]}
		end
		
		if( go )
			if( Type( r.objID ) == StringType )
				r.objID = Str.StringToValue( r.objID )
			end
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objID )
			if( IsError( node ))
				if( IsFeature( r, 'parentID' ) )
					node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Str.StringToInteger( r.parentID ) )
				else
					ret = Assoc{"ok":false, "errMsg":"Request not content feature 'parentID'", "data": Undefined }
					go = false
				end
			end
			if( go && IsNotError( node ))
				go = true
			else
				ret = Assoc{"ok":false, "errMsg":"Can not get node by objID", "data": Undefined }
				go = false
			end
		end
		if( go )
			webNode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webNode ) )
				llNode = WebNode.LLNode()
				if( IsError( llNode ) )
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() }
					go = false
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() }
				go = false
			end
		end
		if( go )
			nodeData = llNode.NodeCategoriesGet( node )
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc(), "version": node.pVERSIONNUM }
				go = false
		 	end
		end
		String emptyAttrAname = ""
		Boolean InputAttrIsFind = false
		if( go )
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[1]
					if( cat[1] == r.RFCInputCategoryValue )
						if( attr.ID == r.RFCInputAttributeValue )
							inputValue = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
							Dynamic dAttr 
							for dAttr in attrData.fDefinitions.( cat ).Children
								if( dAttr.ID == attr.ID )
									emptyAttrAname = attr.DisplayName
								end
							end
							InputAttrIsFind = true
						end
					end	
				end
			end
		end
		if( !InputAttrIsFind )
			if( emptyAttrAname )
				ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.AttrInputValueNoFillingXLATEMsg] + ( emptyAttrAname )?( " ( " + emptyAttrAname + " )" ) : "" , "data": Undefined }
			end
			go = false
		end
		if( go )
			if ( Str.StringToValue( r.CacheEnabled ) && r.CachePrefix )
				cache = $LLIAPI.MemcachedUtil.GetValue( prgCtx,	fullCachePrefix )
				if ( cache.ok == true ) && ( cache.found == true )
					SAPData = cache.value
				else
					SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
						prgCtx,
						r.SAPSystemID,
						"",
						r.RFCName,
						Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": inputValue }, "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" }}
					)
					cache = $LLIAPI.MemcachedUtil.SetValue( prgCtx,	fullCachePrefix, SAPData, 8 )
				end
			else
				Dynamic oP = Web.FromJSON( Web.Unescape( r.RFCOutputData ) )
				SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
					prgCtx,
					r.SAPSystemID,
					"",
					r.RFCName,
					Assoc{r.RFCInputParam: Assoc{ "name": r.RFCInputParam, "value": inputValue }, "I_USER": Assoc{ "name": "I_USER", "value": "OTEXT" }},
					undefined,
					op
				)
			end
			if( SAPData.ok )
				Dynamic	d, RFCOutputData = Web.FromJSON( Web.Unescape( r.RFCOutputData ) )
				String	sep = "</br>"
				String	oValue = ""
				Assoc	aValue
				
				if( RFCOutputData )
					for d in RFCOutputData
						if( d.value && IsFeature( SAPData.SAPreturn, d.value ) )
							oValue += d.prefix + ": " + Str.String( SAPData.SAPreturn.( d.value ) ) + sep
							aValue.( d.prefix ) = Str.String(SAPData.SAPreturn.( d.value ) )
							//aValue.( d.prefix ) = "5778678698798798.8768758756"
						end
					end
					ret = Assoc{"ok":true, "SAPreturn":oValue, "SAPreturnRaw":aValue, "errMsg":"" }
				else
					ret = Assoc{"ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.RFCOutputDataInvalidFormatXLATEMsg]}
				end
			else
				ret = Assoc{"ok":false, "errMsg": SAPData.errMsg }
			end
		end
		
		return ret
	end
	
	function Assoc getSecurityTemplates( Object prgCtx, string query, integer limit )
		assoc ret 
		string sqlStr = str.format( "select distinct top %1 TemplateID [id], TemplateName [name] from PAWDPermTemplatesData where upper([TemplateName]) like( N'%%" + Str.Upper( query ) + "%%' )", limit )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return ret
	end
	
	function Assoc getSearchLinkedObjects(
		object prgCtx,
		integer initialObjectID = undefined,
		integer	initialParentID = undefined,
		integer parentClassifications = 0,
		string nickname = undefined,
		string	documentname = "",
		boolean withVersions = true,
		string data = "",
		dynamic defaultParentID = -1
	)
		if( type( defaultParentID ) == StringType )
			defaultParentID = str.stringToInteger( defaultParentID )
		end
		if( defaultParentID > 0 )
			initialParentID = defaultParentID
			initialObjectID = undefined
		end
		Assoc		ret = Assoc{ "ok":true, "errMsg":"" }, res
		String		sqlSearch, getInitialParentSQL = ""
		Dynamic		item
		
		Integer		ownerid = 0
		boolean		nickNameAdded = false,
					useClassification = false
		List		classifications = {}
		
		if( data == "" || isUndefined( data ) )
			data = '[]'
		end
		if IsDefined(parentClassifications) && parentClassifications > 0
			DAPINODE rootClassifcation  = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentClassifications)
			if IsUndefined(rootClassifcation) || IsError(rootClassifcation)
				//do nothing
			else
				List tmpClassifList = $DOCTEMPLATES.Util.GetChilds(prgCtx, rootClassifcation)
				Dynamic classifItem
				for classifItem in tmpClassifList
					classifications = {@classifications, classifItem.id}
				end
				useClassification = true
			end
		end
		
		if( initialObjectID ) 
			//
			Integer	permitedCategory = -1
			Dynamic	copySettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'AksPrcCopyBWPRSettings' )
			if( Type( copySettings.permitedCategory ) == StringType )
				permitedCategory = Str.StringToValue( copySettings.permitedCategory )
			else
				permitedCategory = copySettings.permitedCategory
			end
			
			String	sqlStr = 	"with recurs( SubType, DataID, ParentID, OwnerID, Name ) as " + 
								"( " +
								"select dt.SubType, dt.DataID, dt.ParentID, dt.OwnerID, dt.Name from DTree as dt where DataID = " + Str.String( initialObjectID ) + " " +
								"union all " +
								"select dt1.SubType, dt1.DataID, dt1.ParentID, dt1.OwnerID, dt1.Name from DTree as dt1 " +
								"inner join recurs as r on ( r.ParentID = dt1.DataID or r.ParentID = -dt1.DataID ) and dt1.SubType <> 144 " +	
								") " +
								"select distinct ll.DefID, r.* from recurs as r " +
								"inner join LLAttrData as ll on ll.ID = r.DataID and ll.DefID = " + Str.String( permitedCategory ) + " " +
								"where r.SubType in (0, 848) " //+ 
								//"and r.OwnerID  != " + Str.String( recycleBinVolume ) + " and r.OwnerID != -" + Str.String( recycleBinVolume )
			Dynamic sRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( sRes.ok && Length( sRes.data ) > 0 )
				initialParentID = sRes.data[1].DataID
			end
			res	=	$SSCommon.Utils.execSQL( prgCtx, this, getInitialParentSQL )
			if( res.ok && Length( res.data ) > 0 )
				initialParentID = Math.abs(res.data[1].DataID)
			end
		end 
		String	recursSql = ""
		if( initialParentID )
			/*
			recursSql =  "with recurs(Name, DataID, ParentID, SubType, VersionNum, OwnerID) as "
			recursSql += " ( "
			recursSql += " select distinct 		dt.Name, "
			recursSql += " 						dt.DataID, " 
			recursSql += " 						dt.ParentID, " 
			recursSql += " 						dt.SubType, "
			recursSql += " 						dt.VersionNum, "
			recursSql += " 						dt.OwnerID "
			recursSql += " 	from [DTree] as dt "
			recursSql += " 	where dt.ParentID = " + Str.String( initialParentID ) + " or dt.ParentID = -" + Str.String( initialParentID )
			recursSql += " 	union all "
			recursSql += " 	select  dt.Name, " 
			recursSql += " 						dt.DataID, " 
			recursSql += " 						dt.ParentID, " 
			recursSql += " 						dt.SubType, "
			recursSql += " 						dt.VersionNum, "
			recursSql += " 						dt.OwnerID "
			recursSql += " 	from [DTree] as dt "
			recursSql += " 	inner join recurs as t on t.DataID = dt.ParentID "
			recursSql += " )"
			*/
			recursSql =  "with recurs(Name, DataID, ParentID, SubType, VersionNum, OwnerID) as "
			recursSql += " ( "
			recursSql += " select dt.Name, "
			recursSql += " 		dt.DataID, "
			recursSql += " 		dt.ParentID, "
			recursSql += " 		dt.SubType, "
			recursSql += " 		dt.VersionNum, "
			recursSql += " 		dt.OwnerID from DTree dt "
			recursSql += " inner join DTreeAncestors an on an.DataID = dt.DataID "
			recursSql += " where an.AncestorID = " + Str.String( initialParentID ) + " or an.AncestorID = -" + Str.String( initialParentID )
			recursSql += " ) "
			
			if( nickname )
				recursSql += " select top 100 count(*) as [Count], [Name], [DataID], [ParentID], [SubType], "
			else
				recursSql += " select top 100 count(*) as [Count], [Name], [DataID], [ParentID], [SubType], "
			end
			if( withVersions )
				recursSql += " MAX([VersionNum]), "
			end
			recursSql += " OwnerID "
			recursSql += " from recurs as dt "
		end
		if( data )
			string sData = Web.Unescape( data )
			Dynamic	objData = Web.FromJSON( sData )
			if( IsDefined( objData ) && IsNotError( objData ) && Length( objData ) >= 0 )
				if( nickname )
					if( initialParentID )
						sqlSearch =  recursSql
					else
						sqlSearch = "select distinct top 100 dt.Name, nn.Nickname, dt.DataID, dt.SubType"
						if( withVersions )
							sqlSearch +=", MAX( dt.VersionNum ) "
						end
						sqlSearch +=" ,dt.OwnerID from [DTree] as dt "
					end
					sqlSearch +=" left join [Nickname] as nn on nn.[ID]=dt.[DataID]"
					nickNameAdded = true
					if (useClassification)
						sqlSearch += " inner join LLClassify llc on llc.[ID] = dt.[DataID]"
					end
				else
					if( initialParentID )
						sqlSearch =  recursSql
					else
						// By Name
						sqlSearch = "select top 100 dt.Name, dt.DataID, dt.SubType"
						if( withVersions )
							sqlSearch +=", MAX( dt.VersionNum ) "
						end
						sqlSearch +=" ,dt.OwnerID from [DTree] as dt "
						if (useClassification)
							sqlSearch += " inner join LLClassify llc on llc.[ID] = dt.[DataID]"
						end
					end
				end
				/*
				sqlSearch = "with AllRecords as "
				sqlSearch += "( " 
				sqlSearch += "select distinct DENSE_RANK() OVER ( ORDER BY dt.DataID ) AS rID, dt.Name, dt.DataID from DTree as dt"
				*/
				Integer k, i = 1
				String	wereStr = " where abs(dt.OwnerID) != abs(" + Str.String( ownerid ) + ") and dt.SubType in ( 144 ) "
				for item in objData					
					if( item.defvalues && Type( item.defvalues ) == StringType )
						item.defvalues = Str.StringToValue(  Web.Unescape( item.defvalues ) )
					end
					sqlSearch +=	" inner join LLAttrData as ll" + Str.String( i ) + " on dt.DataID = ll" + Str.String( i ) + ".ID and ll" + Str.String( i ) + ".DefID = " + Str.String( item.category )
					sqlSearch +=	" and ll" + Str.String( i ) + ".AttrID = " + Str.String( item.attribute )					
					if( withVersions )
						sqlSearch +=	" and ll" + Str.String( i ) + ".VerNum = dt.VersionNum"
					end
					if( item.value )
						if( item.type in { -1, $PAWDATTRIBUTES_String_Attr, $PAWDATTRIBUTES_String_SAP_Request_Attr, $PAWDATTRIBUTES_String_SAP_Manual_Select_Attr, $PAWDATTRIBUTES_String_Document_Number_Attr, $PAWDATTRIBUTES_String_Table_Select_Attr, $PAWDATTRIBUTES_String_PopUp_Attr, \
							10888 } ) // 10888 - Text: Complete Number
							//wereStr +=	" and ll" + Str.String( i ) + ".ValStr = N'" + item.value + "' "
							wereStr +=	" and upper( ll" + Str.String( i ) + ".ValStr) like( upper( N'%" + Str.String( item.value ) + "%' ) ) "
						elseif( item.type in { 2, $PME_DocsDictionaryAttr, $PAWDATTRIBUTES_Integer_Attr, $PAWDATTRIBUTES_DocumentLink_Integer_Attr, $PAWDATTRIBUTES_User_Attr } )
							wereStr +=	" and ll" + Str.String( i ) + ".ValInt = " + Str.String( item.value ) + " "
						elseif( item.type in { -7, $PAWDATTRIBUTES_Date_Attr } )
							wereStr +=	" and CONVERT ( VARCHAR( 10 ), ll" + Str.String( i ) + ".ValDate, 103 ) = '" + Str.String( item.value ) + "' "
						end
					elseif( item.defvalues && Length( item.defvalues ) > 0 && item.requiredfield )
						Dynamic dv
						if( Type( item.defvalues ) == StringType )
							item.defvalues = Str.StringToValue( "{" + item.defvalues + "}" )
						end 
						if( item.type in { 2, $PME_DocsDictionaryAttr, $PAWDATTRIBUTES_Integer_Attr, $PAWDATTRIBUTES_DocumentLink_Integer_Attr, $PAWDATTRIBUTES_User_Attr  } )							
							wereStr +=	" and ll" + Str.String( i ) + ".ValInt in ( " + Str.Join( item.defvalues, ' ,' ) + ") "
						elseif( item.type in { -1, $PAWDATTRIBUTES_String_Attr, $PAWDATTRIBUTES_String_SAP_Request_Attr, $PAWDATTRIBUTES_String_SAP_Manual_Select_Attr, $PAWDATTRIBUTES_String_Document_Number_Attr, $PAWDATTRIBUTES_String_Table_Select_Attr, $PAWDATTRIBUTES_String_PopUp_Attr,
								10888 } )// 10888 - Text: Complete Number
							wereStr +=	" and ( "
							k = 1
							for dv in item.defvalues
								if( k == 1 )
									wereStr +=	" upper( ll" + Str.String( i ) + ".ValStr) like( upper( N'%" + Str.String( dv ) + "%') ) "
								else
									if( isFeature( item, 'orand' ) )
										if( item.orand == 'and' )
											wereStr +=	" or upper( ll" + Str.String( i ) + ".ValStr) like( upper( N'%" + Str.String( dv ) + "%') ) "
										else
											wereStr +=	" or upper( ll" + Str.String( i ) + ".ValStr) like( upper( N'%" + Str.String( dv ) + "%') ) "
										end
									else
										wereStr +=	" or upper( ll" + Str.String( i ) + ".ValStr) like( upper( N'%" + Str.String( dv ) + "%') ) "
									end
								end
								k+=1
							end
							wereStr +=	" ) "
						elseif( item.type in { -7, $PAWDATTRIBUTES_Date_Attr } )
							k = 1
							wereStr +=	" and ( "
							for dv in item.defvalues
								dv = Str.ReplaceAll( dv,"""","")
								if( k == 1 ) 
									wereStr +=	" CONVERT ( VARCHAR( 10 ),ll" + Str.String( i ) + ".ValDate, 103 ) = '" + dv + "' "
								else
									if( isFeature( item, 'orand' ) )
										if( item.orand == 'and' )
											wereStr +=	" or CONVERT ( VARCHAR( 10 ), ll" + Str.String( i ) + ".ValDate, 103 ) = '" + dv + "' "
										else
											wereStr +=	" or CONVERT ( VARCHAR( 10 ), ll" + Str.String( i ) + ".ValDate, 103 ) = '" + dv + "' "
										end
									else
										wereStr +=	" or CONVERT ( VARCHAR( 10 ), ll" + Str.String( i ) + ".ValDate, 103 ) = '" + dv + "' "
									end
								end
								k+=1
							end
							wereStr +=	" ) "
						end
					end
					i+=1
				end
				if( documentname )
					wereStr += " and upper( dt.[Name] ) like( upper( N'%" + documentname +"%' ) ) "
					if (useClassification)
						wereStr += " and llc.UserClassified = 'true' and llc.Status = 'accepted'"
						wereStr += " and llc.CID in (" + Str.String(classifications)[2:-2] + ")"
					end
				end
				if( nickname )
					wereStr += " and upper( nn.[Nickname] ) like( upper( N'%" + nickname +"%' ) ) "
					if (useClassification)
						wereStr += " and llc.UserClassified = 'true' and llc.Status = 'accepted'"
						wereStr += " and llc.CID in (" + Str.String(classifications)[2:-2] + ")"
					end
				end
				sqlSearch += wereStr
				if( nickNameAdded )
					if( withVersions )
						sqlSearch += " group by [Name], [DataID], [ParentID], [SubType], [OwnerID], [Nickname]"
					else
						sqlSearch += " group by [Name], [DataID], [SubType], [ParentID], [VersionNum], [OwnerID], [Nickname]"
					end
				else
					if( withVersions )
						sqlSearch += " group by [Name], [DataID], [ParentID], [SubType], [OwnerID]"
					else
						sqlSearch += " group by [Name], [DataID], [SubType], [ParentID], [VersionNum], [OwnerID]"
					end
				end
				
				//sqlSearch +=	" ) as [Res] "
				
				/*
				sqlSearch += ") "
				sqlSearch += "select * from AllRecords as t  "
				sqlSearch += "where rID BETWEEN " + Str.String( startRow )+ " AND " + Str.String( endRow )+ " "
				sqlSearch += "order by t.rID asc "
				*/
				ret	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlSearch )
			else
				ret = Assoc{"ok":false, "errMsg":"Invalid parameter (data)"}
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Missed parameter (data)"}
		end 
		return ret 
	end
	
	function string getDisplayDataForAttrClassPath( Object prgCtx, DAPINODE node, Assoc attr, list assignClass = {}  )
		string resultValue
		if( IsDefined( node ) && isNotError( node ) )
			Dynamic nodeClass = ( Length(assignClass)> 0 ) ? 
							Assoc{"ok":true, "value":assignClass} :
							.getNodeClassifications( prgCtx, node.pID ),
					availableClass = web.fromJSON( attr.settingsForClassAllow )
			
			List displayClasses
			integer i, j
			
			if( nodeClass.ok && type( availableClass ) == ListType )
				if( !attr.AllowedAll )
					for( i = 1; i <=Length( nodeClass.value ); i+=1 )
						for( j = 1; j <= Length( availableClass ); j+=1 )
							if( nodeClass.value[i] == availableClass[j] )
								displayClasses = list.setAdd( displayClasses,  availableClass[j] )
							end
						end
					end
				else
					displayClasses = nodeClass.value
				end
				
				string classPath
				
				for( i = 1; i <=Length( displayClasses ); i+=1 )
							
					node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( displayClasses[i] ) )
					if( node && IsNotError( node ) )
						classPath += node.pName
						Dynamic	parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pPARENTID )
						
						while ( IsNotError( parentNode ) && parentNode.pSubType != 198)
							classPath = parentNode.pName + "::" + classPath
							parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, parentNode.pPARENTID )
						end 
						
						resultValue += classPath
						resultValue += "</br>"
						classPath = ""
					end
				end
			end
		end
		return resultValue
	end
	
	function string getDisplayDataForDocLinkAttr( Object prgCtx, Assoc attrDef, DAPINODE node )
		string displayValue = "(" + Str.String( node.pID ) + ") " + node.pName
		dynamic attrsForDisplayed, v
		frame attrData
		Object	llnode
		Assoc	nodeData, attribute
		Boolean ok = false
		List	defineDocCategories, cat
		RecArray resultData = RecArray.Create( {"value", "order", "delimiter" } )
		
		if( isFeature( attrDef, 'attrsForDisplayed' ) )
			attrsForDisplayed = Web.FromJSON( attrDef.attrsForDisplayed )
		end
		
		if( isDefined( attrsForDisplayed ) && isNotError( attrsForDisplayed ) && Length( attrsForDisplayed ) > 0 )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			nodeData = llnode.NodeCategoriesGet( node )
			if( nodeData.OK )
				attrData = nodeData.AttrData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				if( Length( defineDocCategories ) > 0 )
					ok = true
				end
		 	end
		end
		if( ok )
			for cat in defineDocCategories
				for attribute in attrsForDisplayed
					if( isFeature( attribute.category && attrData.fData.( cat ).Values[ 1 ], attribute.attribute ) )
						if( cat[1] == attribute.category && attrData.fData.( cat ).Values[ 1 ].( attribute.attribute ).Values )
							for v in attrData.fData.( cat ).Values[ 1 ].( attribute.attribute ).Values
								if( v )
									// todo: rework for other attributes types
									RecArray.AddRecord(resultData, { str.string( v ), attribute.ordering, attribute.delimiter } )
								end
							end
						end
					end
				end
			end
		end
		
		if( length( resultData ) > 0 )
			RecArray.Sort(resultData, "order", false )
			displayValue = ""
			integer i = 1
			for v in resultData
				displayValue += v.value
				if( i < Length( resultData ) )
					displayValue += v.delimiter
				end
				i+=1
			end
		end
		return displayValue
	end
	
	function Assoc getUnSubsciberUsersSettings( object prgCtx )
		Assoc		ret
		Dynamic		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'UnSubsciberUsersSettings' )
		
		if( settings )
			ret = Assoc{'ok':true, 'data':settings, 'errMsg':''}
		else
			ret = Assoc{'ok':true, 'data':{}, 'errMsg':'Can not get settings data.'}
		end
		return ret
	end
	
	function Assoc AttrDefCheckRequired( Object prgCtx, Assoc data, Assoc definitions )
		Assoc res = Assoc{"ok":false, "cat":{}}
		Dynamic	def, child
		List	defineDocCategories  = Assoc.Keys( definitions )
		for def in defineDocCategories
			for child in definitions.( def ).Children
				Dynamic value = data.( def ).Values[1].(child.ID).Values[1]
				Boolean isRequired = child.Required
				if( isRequired && !value )
					res = Assoc{"ok":true, "cat":def}
					break
				end
			end
			if( res.ok == true )
				break
			end
		end
		return res
	end
	
	function void startFillProcurmentContractsProfile( Object prgCtx, RecArray data, Dynamic requiredValues, String requiredName )
		Dynamic		item
		RecArray	cacheArray = RecArray.Create( {"ChildID", "ChangedAttrName", "ChangedAttrValue" } )
		
		for item in data
			RecArray.AddRecord( cacheArray, { item.DataID, requiredName, requiredValues } )
		end
		
		for item in cacheArray
			$PAWDATTRIBUTES.Utils.updateProcurmentContractsProfileRow( prgCtx, item )
		end
		
	end
	
	function Assoc updateProcurmentContractsProfileRow( Object prgCtx, Record row )
		
		Assoc	ret = Assoc{"ok":false, "errMsg":"undefined error" }
		Boolean	go = false, attrIsFind = false
		Dynamic	llnode, nodeData, attrData, attrDefData, defineDocCategories, cat, attr, attrDef,
				node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( row.ChildID ) )
				
		if( node && IsNotError( node ) )
			
			llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			if( IsNotError( llnode ) )
				go = true
			else
				ret = Assoc{"ok":false, "errMsg":"Can not get llnode by objID = " + Str.String( row.ChildID ) }
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Can't get node by ID= " + Str.String( row.ChildID ) }
		end
		
		if( go )
			nodeData = llnode.NodeCategoriesGet( node )
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData
		 		attrDefData = nodeData.AttrData.fDefinitions
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			else
				go = false
				ret = Assoc{"ok":false, "errMsg":"Can not get attrs data for object objID = " + Str.String( node.pID ) }
			end
		end
		
		if ( go )
			go = false
			for cat in defineDocCategories
				attrIsFind = false
				for attr in attrData.fData.( cat ).values[1]
					for attrDef in attrDefData.( cat ).Children
						String	S1 = Str.Trim( attrDef.DisplayName ), S2 = Str.Trim( row.ChangedAttrName )
						if( attrDef.ID == attr.ID && S1 == S2 )
							attrIsFind = true
							attrData.fData.( cat ).values[1].( attr.ID ).Values[1] = row.ChangedAttrValue
						end
					end
				end
				
				if (attrIsFind)
					llnode.NodeCategoriesUpdate ( node, attrData )
				end
			end
		end
		return	ret
	end
	
	function boolean checkAutoGenerated( Object prgCtx, Integer DocID = undefined )
		if( isDefined( DocID ) )
			String	sqlCheck =	" select [Number] from [PAWDDocNumbers] where NodeID="+Str.String( DocID )
			Assoc	res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlCheck )
			if( res.ok && Length( res.data ) > 0 )
				if( res.data[1].Number )
					return true
				else
					return false
				end
			else
				return false
			end
		else
			return false
		end
	end
	
	function String	getNewRegNodeName( Object	prgCtx, Integer	parentID, String	value, Integer nodeID = undefined, Integer iter = 1 )
		String	newName = value,
				sqlCheck
		if( nodeID )
			sqlCheck = "select [DataID] from [DTree] where [ParentID] = " + Str.String( parentID ) + " and NodeID != " + Str.String( nodeID ) + " and [Name]=N'" + value + "'"
		else
			sqlCheck = "select [DataID] from [DTree] where [ParentID] = " + Str.String( parentID ) + " and [Name]=N'" + value + "'"
		end
		Assoc	res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlCheck )
		if( res.ok && Length( res.data ) > 0 )
			List parts = Str.Elements( newName, "_("+Str.String(iter)+")" ) 
			if( Length( parts ) > 0 )
				newName = parts[1]+"_("+Str.String(iter)+")"
			else
				newName = newName+"_("+Str.String(iter)+")"
			end
			sqlCheck = "select [DataID] from [DTree] where [ParentID] = " + Str.String( parentID ) + " and [Name]=N'" + newName + "'"
			res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlCheck )
			if( res.ok && Length( res.data ) > 0 )
				newName = getNewRegNodeName( prgCtx, parentID, value, nodeID, iter+1 )
			end
		end
		return newName
	end
	
	function Assoc	genNewDocNumber( Object prgCtx, DAPINODE node, Assoc cacheAttrData, Assoc cacheAttrDefinitions )
		Assoc		templateData, parentWsData, nodeData, ret = Assoc{"ok":true, "errMsg":"", "doRename": false }
		DAPINODE	wsNode, parentnode, currentNode, containerAttrNode
		List		catList = Assoc.Keys( cacheAttrData )
		Dynamic		t, item, cat, attr, attrDef, rules, template,llnode, attrData, defineDocCategories
		Integer		regAttrID, regAttrCatID
		Boolean		go = false, doRename = false
		String		docNumberStr
		
		for cat in catList
			for attrDef in cacheAttrDefinitions.( cat ).Children
				if( attrDef.Type == $PAWDATTRIBUTES_String_Document_Number_Attr )
					regAttrID = attrDef.ID
					regAttrCatID = cat[1]
					if( IsFeature( attrDef, 'RenameDocument' ) && attrDef.RenameDocument )
						doRename = true
					end
					template = attrDef.template
					rules = Web.FromJSON( attrDef.Rule )
					if!( rules )
						rules = {}
					end
					go = true
					break
				end
			end
			if( go )
				break
			end
		end
		if( go )
			for item in rules
				if( item.location.bws )
					parentWsData = $PAWDATTRIBUTES.Utils.findParentWS( prgCtx, node )
					if( parentWsData.ok )
						wsNode =	parentWsData.data
						containerAttrNode = wsNode
					else
						ret = Assoc{"ok":false, "errMsg":parentWsData.errMsg }
						break
					end
				elseif( item.location.parent )
					parentnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pPARENTID ) )
					containerAttrNode = parentnode
				elseif( item.location.current )
					currentNode = node
					containerAttrNode = currentNode
				else
					ret = Assoc{"ok":false, "errMsg":"Invalid parameter format Location"}
				end
				if( !( IsDefined( containerAttrNode ) && IsNotError( containerAttrNode ) ) )
					ret = Assoc{"ok":false, "errMsg":"Can not get node of attribute settings." }
					break
				end
				if( ret.ok )
					if( containerAttrNode != node )
						if( ret.ok )
							
							llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
							if( IsError( llnode ) )					
								ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
								break
							end
						end
						if( ret.ok )
							nodeData = llnode.NodeCategoriesGet( containerAttrNode )
							if( nodeData.OK )
								attrData			= nodeData.AttrData.fData
								defineDocCategories	= nodeData.AttrData.AttrGroupList()
							else
								ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( containerAttrNode.pID ), "data": "", "version": containerAttrNode.pVERSIONNUM }
								break
							end
						end
					else
						attrData			= cacheAttrData
						defineDocCategories	= catList
					end
				end
				if( attrData )
					for cat in defineDocCategories
						if( item.categoryId && item.categoryId && item.key )
							if( cat[1] == Str.StringToInteger( item.categoryId ) )
								for attr in attrData.( cat ).values[1]
									if( attr.ID == Str.StringToInteger( item.attributeId ) )
										Dynamic	val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
										templateData.( item.key ) = ( val ) ? val : ""
									end
								end
							end
						end
					end
				end
			end
			if( ret.ok )
				docNumberStr = template
				for t in Assoc.Keys( templateData )
					 docNumberStr = Str.ReplaceAll( docNumberStr, "{" + t + "}", Str.String( templateData.( t ) ) )
				end
				Assoc genDocNumberData = $PAWDATTRIBUTES.Utils.GeneraneNextDocNumber( prgCtx, node.pID, node.pPARENTID )
				if ( genDocNumberData.ok )
					String	_Num = Str.String( genDocNumberData.data[2][1].Number )
					if( _Num && Length( _Num ) < 4 )
						while( Length( _Num ) < 4 )
							_Num = "0"+ _Num
						end
					end
					docNumberStr = Str.ReplaceAll( docNumberStr, "{DocNum}", _Num )
					ret = Assoc{"ok":true, "errMsg":"", "data": Assoc{ "number" : docNumberStr, "doRename" : doRename, "attrID":regAttrID, "catID":regAttrCatID } }
					String	sqlUpdate = "update [PAWDDocNumbers] set [FullNumber] = N'"+docNumberStr+"' where [NodeID]=" + Str.String( node.pID )
					$SSCommon.Utils.execSQL( prgCtx, this, sqlUpdate )
				else
					ret = genDocNumberData
				end
			end
		else
			ret = Assoc{"ok":false, "errMsg":"!!!!!!!!!!!!!!!!!!", "doRename": false }
		end
		return	ret
	end
	
	function void SetNickNameNumber( Object prgCtx, Integer objID, string value ) 
		dynamic attr, cat, llnode, attrData, attrDefData, defineDocCategories
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, objID )
		if( IsNotError( node ) )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			if( IsError( llnode ) )	
				return
			end
			Assoc nodeData = llnode.NodeCategoriesGet( node )
			if( nodeData.OK )
				attrData			= nodeData.AttrData
				attrDefData			= nodeData.AttrData.fDefinitions
				defineDocCategories	= nodeData.AttrData.AttrGroupList()
			else
				return
			end
		end
		boolean find = false
		for cat in defineDocCategories
			for attr in attrDefData.( cat ).children 
				switch attr.Type
					case 610
						attrData.fData.( cat ).values[1].( attr.ID ).Values = { value }
						find = true
						break
					end
				end	
			end
			if( find )
				break
			end
		end
		if( find )
			llnode.NodeCategoriesUpdate ( node, attrData )
		end
	end
	
	script setSystemName
		function Assoc	setSystemName(	Object prgCtx, Integer objID, String template, string docRenameTemplate ='', 
										Dynamic rules = undefined, integer minimumNumberDigits = 4, dynamic attrCache = undefined )
			
			Dynamic		item, llnode, updateNode, attrData, attrDefData, defineDocCategories, cat, attr, attrDef, t
			Assoc		templateData, ret = Assoc{"ok":true, "errMsg":"", "doRename": false }
			DAPINODE	containerAttrNode, node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, objID )
			String		systemNameStr, newDocumentNameStr, seqDef = ""
			Boolean		doRename = false, blockRename = false, 
						systemNameWithSeq = false, newDocNameWithSeq = false
			integer		aID, cID
			if( IsNotError( node ) )
				for item in rules
					if( item.location.bws )
						Assoc parentWsData = $PAWDATTRIBUTES.Utils.findParentWS( prgCtx, node )
						if( parentWsData.ok )
							containerAttrNode = parentWsData.data
						else
							ret = Assoc{"ok":false, "errMsg":parentWsData.errMsg }
							break
						end
					elseif( item.location.parent )
						containerAttrNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pPARENTID ) )
					elseif( item.location.current )
						containerAttrNode = node
					else
						ret = Assoc{"ok":false, "errMsg":"Invalid parameter format Location"}
						break
					end
					
					if( !( IsDefined( containerAttrNode ) && IsNotError( containerAttrNode ) ) )
						ret = Assoc{"ok":false, "errMsg":"Can not get node of attribute settings." }
						break
					end
					
					if( ret.ok )
						llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
						if( IsError( llnode ) )					
							ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
							break
						end
					end
					
					if( ret.ok )
						Assoc nodeData = llnode.NodeCategoriesGet( containerAttrNode )
						if( isDefined( attrCache ) && isFeature( attrCache, "objectValue" ) &&
				 			isDefined( attrCache.objectValue ) && isFeature( attrCache.objectValue, "objectValue" ) &&
				 			isDefined( attrCache.objectValue.objectValue ) )
				 			
				 			nodeData.AttrData.fData = attrCache.objectValue.objectValue.fData
				 			nodeData.AttrData.fDefinitions = attrCache.objectValue.objectValue.fDefinitions
				 		end
						if( nodeData.OK )
							attrData			= nodeData.AttrData
							attrDefData			= nodeData.AttrData.fDefinitions
							defineDocCategories	= nodeData.AttrData.AttrGroupList()
						else
							ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( containerAttrNode.pID ), "data": "", "version": containerAttrNode.pVERSIONNUM }
							break
						end
					end
					
					if( attrData )
						for cat in defineDocCategories
							cID = ( Type( item.categoryId ) == StringType )?
											Str.StringToInteger( item.categoryId ):item.categoryId
							aID = ( Type( item.attributeId ) == StringType )?
											Str.StringToInteger( item.attributeId ):item.attributeId
							if( item.categoryId && item.categoryId && item.key )
								if( cat[1] == cID )
									//attr loop start
									for attr in attrData.fData.( cat ).values[1]
										if( attr.ID == aID )
											Dynamic val 
											switch item.attributeType
												case 600
													Dynamic adef
													for adef in attrDefData.(cat).Children
														if( adef.ID == attr.ID )
															break
														end
													end
													val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
													if IsDefined(val)
														String	dTable = adef.DictionaryTableName,
																dPK = adef.CurrentPrimaryKey
														String  dSql =	"select [" + item.dictionaryValueField + "] from " +
																		"[" + dTable + "] where [" + dPK + "]=" + Str.String( val )
														Dynamic dRes = $SSCOMMON.Utils.execSQL( prgCtx, this, dSql )
														if( dRes.ok && Length( dRes.data  ) > 0 )
															val = Str.String( dRes.data[1].( item.dictionaryValueField ) )
														end
													end
												end
												case 10058, 630, -7, 13 //Date
													val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
													if IsUndefined(val)
														val = ''
													else
														if IsFeature(item, "dateFormat") && IsDefined(item.dateFormat) && Length(item.dateFormat) > 0
															val = Date.DateToString(val, item.dateFormat)
														else
															//default
															val = Date.DateToString(val, "%d.%m.%y")
														end
													end
												end
												case 5, 670	// Flag: Checkbox, PAWD ( Flag: Checkbox )
													Dynamic adef
													String attrDisplayName
													for adef in attrDefData.(cat).Children
														if( adef.ID == attr.ID )
															attrDisplayName = adef.DisplayName
														end
													end
													
													if attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
														val = " - " + attrDisplayName
													else
														val = ""
													end
												end
												default
													val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
												end
											end
											templateData.( item.key ) = Assoc{"value":( val ) ? val : "","isSeqKey":item.isSeqKey}
										end
									end
									//attr loop end
								end
							end
						end
					end
				end
				
				if( ret.ok )
					systemNameStr = template
					newDocumentNameStr = (docRenameTemplate)?docRenameTemplate:systemNameStr
					
					systemNameWithSeq = !!( Str.Locate( systemNameStr, '{SeqInCat}' ) > 0 )
					newDocNameWithSeq = !!( Str.Locate( newDocumentNameStr, '{SeqInCat}' ) > 0 )
					
					for t in Assoc.Keys( templateData )
						Dynamic	tD = templateData.( t ).value
						if( Type( tD ) == Assoc.AssocType )
							blockRename = true
						end
						systemNameStr = Str.ReplaceAll( systemNameStr, "{" + t + "}", Str.String( templateData.( t ).value ) )
						newDocumentNameStr = Str.ReplaceAll( newDocumentNameStr, "{" + t + "}", Str.String( templateData.( t ).value ) )
						if( templateData.( t ).isSeqKey )
							if( length( seqDef ) > 1)
								seqDef += "-" 
							end
							seqDef += Str.String( templateData.( t ).value )
						end
					end
					
					if( length( seqDef ) == 0 )
						seqDef = "---IsDefaultSeguence---"
					end
					String	_Num
					if( systemNameWithSeq || newDocNameWithSeq )
						integer seqNum = getSysnameSequence( prgCtx, objID, cID, seqDef )
						_Num = Str.String( seqNum )
						if(!minimumNumberDigits)
							minimumNumberDigits = 4
						end
						if( _Num && Length( _Num ) < minimumNumberDigits )
							while( Length( _Num ) < minimumNumberDigits )
								_Num = "0"+ _Num
							end
						end
						systemNameStr = Str.ReplaceAll( systemNameStr, "{SeqInCat}", _Num )
						newDocumentNameStr = Str.ReplaceAll( newDocumentNameStr, "{SeqInCat}", _Num )
					end
					
					systemNameStr = Str.ReplaceAll( systemNameStr, ":", "_" )
					newDocumentNameStr = Str.ReplaceAll( newDocumentNameStr, ":", "_" ) 
					
					if( Length( newDocumentNameStr ) >= 237 )
						newDocumentNameStr = newDocumentNameStr[1:237] 
					end
					
					if( newDocumentNameStr == "" || isUndefined( newDocumentNameStr ) )
						newDocumentNameStr = systemNameStr
					end
					
					String sqlChExist = "select * from DTree where ParentID = " + Str.String( node.pPARENTID ) +
										" and DataID !=" + Str.String(node.pID) +
										" and Name = N'" + newDocumentNameStr + "'"
					
					if ( IsDefined( $LLIAPI.DeletedItemsVolDataID ) )
						sqlChExist += " and OwnerID != -" + Str.String($LLIAPI.DeletedItemsVolDataID)
					end
					
					Assoc ch_ = $SSCommon.Utils.execSQL( prgCtx, this, sqlChExist )
					if( ch_.ok && Length( ch_.data ) > 0 )
						newDocumentNameStr = newDocumentNameStr + "_" + Str.String( node.pID )
					end
					
					ret = Assoc{"ok":true, "errMsg":"", "data": systemNameStr }
				end
				
				if( ret.ok )
					
					llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "data": "" }
					else
						Assoc nodeData = llnode.NodeCategoriesGet( node )
						if( nodeData.OK )
							attrData	= nodeData.AttrData
							attrDefData	= nodeData.AttrData.fDefinitions
							Boolean	isNeedUpdate = true
							defineDocCategories	= nodeData.AttrData.AttrGroupList()
							for cat in defineDocCategories
								for attr in attrData.fData.( cat ).values[1]
									for attrDef in attrDefData.( cat ).Children
										if( attrDef.ID == attr.ID )
											if( attrDef.Type == $PAWDATTRIBUTES_String_System_Name_Attr )
												Integer i
												if( IsFeature( attrDef, 'RenameDocument' ) && attrDef.RenameDocument && systemNameStr )
													
													Assoc nodeClass
													if( containerAttrNode.pSubType == 136 )
														nodeClass = $Doctemplates.Util.GetClassificationNodesByNodeId( prgCtx, node.pParentID, true )
													else
														nodeClass = $Doctemplates.Util.GetClassificationNodesByNodeId( prgCtx, node.pID, true )
													end
													Dynamic cl
													if( nodeClass.ok && Length( nodeClass.data ) > 0 )
														for cl in nodeClass.data
															if( cl.pID == attrDef.RenameDocumentClassification )
																doRename = true
															end
															if( IsFeature( attrDef, 'NoRenameDocumentClassification' ) && cl.pID == attrDef.NoRenameDocumentClassification )
																doRename = false
																break
															end
														end	
													end
												end
												
												for( i = 1; i<=Length( attrData.fData.( cat ).values[1].( attr.ID ).Values ); i+=1 )
													Integer L = Length( systemNameStr )
													if( attrDef.Length >= L )
														if(attrData.fData.( cat ).values[1].( attr.ID ).Values[i] != systemNameStr)
															attrData.fData.( cat ).values[1].( attr.ID ).Values[i] = systemNameStr
														else
															isNeedUpdate = false
														end
													else
														isNeedUpdate = false
														ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.exceedsAttrLengthXLATEMsg] }
														break
													end
												end
											end
											
											break
										end
										
										if( !isNeedUpdate )
											break
										end
									end
									
									if( !isNeedUpdate )
										break
									end
								end
								
								if( !isNeedUpdate )
									break
								end
							end
							if( doRename && !blockRename )
								Dynamic l
								Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
								Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
								Assoc newNames
								if ( nodeRetInfo.ok == true && multilingualName.ok == true)
									for l in Assoc.Keys( multilingualName.names )
								    	newNames.( l ) = newDocumentNameStr
								    end
								    updateNode = llnode.NodeRename( node, newNames )
								else
									updateNode = llnode.NodeRename( node, newDocumentNameStr )
								end
								if ( updateNode.OK )
									ret = Assoc{"ok":true, "errMsg":"", "data":newDocumentNameStr, "doRename": doRename }
								else
									ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
								end
							end
							
							if( isNeedUpdate )
								updateNode = llnode.NodeCategoriesUpdate ( node, attrData )
								if ( updateNode.OK )
									ret = Assoc{"ok":true, "errMsg": "" }
								else
									ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
								end
							end
						else
							ret = Assoc{ "ok" : false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "data" : "", "version": containerAttrNode.pVERSIONNUM }
						end
					end
				end
			else
				ret = Assoc{ "ok" : false, "errMsg" : "Can not get node by objID="+Str.String( objID ) }
			end
			return ret
		end
		
		function integer getSysnameSequence( object prgCtx, integer nodeID, integer catID, string defSeq )
			integer seq = 0
			string checkGenerate = "select [Seq] from [KPO_SysNameAssignedNodes] where [NodeID]=%1 and [DefSeq] =N'%2'"
			checkGenerate = str.format( checkGenerate, nodeID, defSeq )
			assoc checkRes = $SSCommon.Utils.execSQL( prgCtx, this, checkGenerate, true )
			if( checkRes.ok && Length( checkRes.data ) <= 0 ) 
				string sqlGen = "declare @catID [bigint]; " +
								"declare @defSeq [nvarchar](248); " +
								"set @catID = %1; " +
								"set @defSeq = N'%2'; " +
								"SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL REPEATABLE READ BEGIN TRANSACTION " +
								"UPDATE KPO_SysNameBlock SET [DateTime] = SYSDATETIMEOFFSET(); " +
								"merge [KPO_SysNameAttributeSeq] targ " +
								"using ( select @catID CatID, @defSeq DefSeq ) source " +
								"on targ.CatID = source.CatID and targ.DefSeq = source.DefSeq " +
								"when matched then update set [Seq]=( select [Seq] + 1 from [KPO_SysNameAttributeSeq] where [CatID]=@catID AND [DefSeq]=@defSeq) " +
								"when not matched then insert ( [CatID], [Seq], [DefSeq], [GenDate] ) values (@catID, 1, @defSeq, getdate() ); " +
								"select [Seq] from [KPO_SysNameAttributeSeq] where [CatID]=@catID  AND [DefSeq]=@defSeq; " +
								"COMMIT TRANSACTION;"
				sqlGen = str.format( sqlGen, catID, defSeq ) 
				assoc genRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlGen, true )
				if( genRes.ok )
					seq = genRes.data[2][1].Seq 
					string sqlSetGenerate = "insert into [KPO_SysNameAssignedNodes] ( [NodeID], [Seq], [DefSeq], [GenDate] ) values( %1, %2, N'%3', getdate() )"
					sqlSetGenerate = str.format( sqlSetGenerate, nodeID, seq, defSeq )
					genRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlSetGenerate, true )
				end
			elseif( checkRes.ok && Length(checkRes.data ) > 0)
				seq = checkRes.data[1].Seq
			end
			
			return seq
		end
	endscript
	
	function Assoc	getDocNumberPrefix( object prgCtx, integer objID, integer parentID, string template, dynamic rules )
		
		dynamic item, cat, attr, attrData, attrWSData, attrParentData, attrCurrentData
		dapinode node, parentnode, wsNode, currentNode, containerAttrNode
		object llNode
		assoc ret = Assoc{"ok":true, "errMsg":"", "doRename": false }, templateData, parentWsData, nodeData, attrDefData
		list defineDocCategories
		
		for item in rules
			if( item.location.bws )
				parentnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( parentID ) )
				parentWsData = $PAWDATTRIBUTES.Utils.findParentWS( prgCtx, parentnode )
				if( parentWsData.ok )
					wsNode =	parentWsData.data
					containerAttrNode = wsNode
					llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
						break
					end
					nodeData = ( IsDefined( attrWSData ) ) ? attrWSData : llnode.NodeCategoriesGet( containerAttrNode )
					attrWSData = nodeData
				else
					ret = Assoc{"ok":false, "errMsg":parentWsData.errMsg }
					break
				end
			elseif( item.location.parent )
				parentnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( parentID ) )
				containerAttrNode = parentnode
				llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
				if( IsError( llnode ) )
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
					break
				end
				nodeData = ( IsDefined( attrParentData ) ) ? attrParentData : llnode.NodeCategoriesGet( containerAttrNode )
				attrParentData = nodeData
			elseif( item.location.current && objID )
				node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( objID ) )
				currentNode = node
				containerAttrNode = currentNode
				llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
				if( IsError( llnode ) )
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
					break
				end
				nodeData = ( IsDefined( attrCurrentData ) ) ? attrCurrentData : llnode.NodeCategoriesGet( containerAttrNode )
				attrCurrentData = nodeData
			else
				ret = Assoc{"ok":false, "errMsg":"Invalid parameter format Location"}
				break
			end
			
			if( !( IsDefined( containerAttrNode ) && IsNotError( containerAttrNode ) ) )
				ret = Assoc{"ok":false, "errMsg":"Can not get node of attribute settings." }
				break
			end
			
			if( ret.ok ) 
				if( nodeData.ok )
					attrData			= nodeData.AttrData
					attrDefData			= nodeData.AttrData.fDefinitions
					defineDocCategories	= nodeData.AttrData.AttrGroupList()
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( containerAttrNode.pID ), "data": "", "version": containerAttrNode.pVERSIONNUM }
					break
				end
			end
			if( attrData )
				for cat in defineDocCategories
					
					if( item.categoryId && item.categoryId && item.key )
						
						if( cat[1] == Str.StringToInteger( item.categoryId ) )
							
							for attr in attrData.fData.( cat ).values[1]
								
								if( attr.ID == Str.StringToInteger( item.attributeId ) )
									Dynamic	val, at
									for at in attrdefData.( cat ).children
										if( at.ID == attr.ID ) 
											break
										end
									end
									if( at.Type != 680 )
										val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
										templateData.( item.key ) = ( val ) ? val : ""
									else
										Dynamic	sapVal = ""
										val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
										if( val )
											Dynamic v, valObj = Web.FromJSON( val )
											if( valObj && IsNotError( valObj ) )
												for v in valObj
													if( v.fieldName == item.sap.field.fieldName )
														sapVal = Str.String( v.value ) 
														break
													end
												end
											end
										end
										templateData.( item.key ) = ( IsDefined( sapVal ) ) ? sapVal : ""
									end
								end
							end
						end
					end
				end
			end
		end
		string prefixStr
		dynamic t
		if( ret.ok )
			prefixStr = template
			for t in Assoc.Keys( templateData )
				 prefixStr = Str.ReplaceAll( prefixStr, "{" + t + "}", Str.String( templateData.( t ) ) )
			end
			return assoc{ 'ok' : true, 'prefix' : prefixStr }
		end
		
		return assoc{ 'ok' : false }
	end
	
	function Assoc	setDocNumber( Object prgCtx, Integer objID, String template, Dynamic rules, String manualRefNumber = Undefined )
		Dynamic		attrWSData, attrParentData, attrCurrentData, item, llnode, updateNode, attrData, attrDefData, defineDocCategories, cat, attr, attrDef, t
		Assoc		templateData, parentWsData, nodeData, ret = Assoc{"ok":true, "errMsg":"", "doRename": false }
		DAPINODE	node, wsNode, parentnode, currentNode, containerAttrNode
		String		docNumberStr
		Boolean		doRename = false
		
		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, objID )
		
		if( IsNotError( node ) )
			for item in rules
				if( item.location.bws ) 
					parentWsData = $PAWDATTRIBUTES.Utils.findParentWS( prgCtx, node )
					if( parentWsData.ok )
						wsNode =	parentWsData.data
						containerAttrNode = wsNode
						llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
						if( IsError( llnode ) )
							ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
							break
						end
						nodeData = ( IsDefined( attrWSData ) ) ? attrWSData : llnode.NodeCategoriesGet( containerAttrNode )
						attrWSData = nodeData
					else
						ret = Assoc{"ok":false, "errMsg":parentWsData.errMsg }
						break
					end
				elseif( item.location.parent )
					parentnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pPARENTID ) )
					containerAttrNode = parentnode
					llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
						break
					end
					nodeData = ( IsDefined( attrParentData ) ) ? attrParentData : llnode.NodeCategoriesGet( containerAttrNode )
					attrParentData = nodeData
				elseif( item.location.current )
					currentNode = node
					containerAttrNode = currentNode
					llnode = $LLIApi.LLNodeSubsystem.GetItem( containerAttrNode.pSubType )
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( containerAttrNode.pID ), "data": "" }
						break
					end
					nodeData = ( IsDefined( attrCurrentData ) ) ? attrCurrentData : llnode.NodeCategoriesGet( containerAttrNode )
					attrCurrentData = nodeData
				else
					ret = Assoc{"ok":false, "errMsg":"Invalid parameter format Location"}
					break
				end
				
				if( !( IsDefined( containerAttrNode ) && IsNotError( containerAttrNode ) ) )
					ret = Assoc{"ok":false, "errMsg":"Can not get node of attribute settings." }
					break
				end
				
				if( ret.ok ) 
					if( nodeData.ok )
						attrData			= nodeData.AttrData
						attrDefData			= nodeData.AttrData.fDefinitions
						defineDocCategories	= nodeData.AttrData.AttrGroupList()
					else
						ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( containerAttrNode.pID ), "data": "", "version": containerAttrNode.pVERSIONNUM }
						break
					end
				end
				if( attrData )
					for cat in defineDocCategories
						if( item.categoryId && item.categoryId && item.key )
							if( cat[1] == Str.StringToInteger( item.categoryId ) )
								for attr in attrData.fData.( cat ).values[1]
									if( attr.ID == Str.StringToInteger( item.attributeId ) )
										Dynamic	val, at
										for at in attrdefData.( cat ).children
											if( at.ID == attr.ID ) 
												break
											end
										end
										if( at.Type != 680 )
											val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
											templateData.( item.key ) = ( val ) ? val : ""
										else
											Dynamic	sapVal = ""
											val = attrData.fData.( cat ).values[1].( attr.ID ).Values[1]
											if( val )
												Dynamic v, valObj = Web.FromJSON( val )
												if( valObj && IsNotError( valObj ) )
													for v in valObj
														if( v.fieldName == item.sap.field.fieldName )
															sapVal = Str.String( v.value ) 
															break
														end
													end
												end
											end
											templateData.( item.key ) = ( IsDefined( sapVal ) ) ? sapVal : ""
										end
									end
								end
							end
						end
					end
				end
			end
			
			if( ret.ok )
				docNumberStr = template
				for t in Assoc.Keys( templateData )
					 docNumberStr = Str.ReplaceAll( docNumberStr, "{" + t + "}", Str.String( templateData.( t ) ) )
				end
				if IsUndefined(manualRefNumber)
					//auto gen ref number
					Assoc genDocNumberData = $PAWDATTRIBUTES.Utils.GeneraneNextDocNumber( prgCtx, node )
					if ( genDocNumberData.ok )
						String	_Num = Str.String( genDocNumberData.data[2][1].Number )
						if( _Num && Length( _Num ) < 4 )
							while( Length( _Num ) < 4 )
								_Num = "0"+ _Num
							end
						end
						docNumberStr = Str.ReplaceAll( docNumberStr, "{DocNum}", _Num )
						ret = Assoc{"ok":true, "errMsg":"", "data": docNumberStr }
						String	sqlUpdate = "update [PAWDDocNumbers] set [FullNumber] = N'"+docNumberStr+"' where [NodeID]=" + Str.String( node.pID )
						$SSCommon.Utils.execSQL( prgCtx, this, sqlUpdate )
					else
						ret = genDocNumberData
					end	
				else
					//check and save manual ref number
					List prefixAndPostfix  = Str.Elements(Str.ReplaceAll(docNumberStr, "{DocNum}", "~"), "~")
					docNumberStr = manualRefNumber
					String manualRefNumberStr = manualRefNumber
					if Length(prefixAndPostfix) == 2
						manualRefNumberStr = Str.ReplaceAll(Str.Upper(manualRefNumber), Str.Upper(prefixAndPostfix[1]), "")
						manualRefNumberStr = Str.ReplaceAll(Str.Upper(manualRefNumberStr), Str.Upper(prefixAndPostfix[2]), "")
						if Length(manualRefNumberStr) > 0
							Integer manualRefNumberInt = Str.StringToInteger(manualRefNumberStr)
							if IsDefined(manualRefNumberInt) && manualRefNumberInt > 0
								//Check this number
								String sqlSelect = "select * from [PAWDDocNumbers] where [FolderID]=" + Str.String( node.pPARENTID )
								sqlSelect += " and [Number] = " + Str.String(manualRefNumberInt)
								Dynamic res = $SSCommon.Utils.execSQL( prgCtx, this, sqlSelect )
								if !res.ok
									ret = Assoc{"ok":false, "errMsg": res.errMsg }
									return ret
								end
								if Length(res.data) > 0
									ret = Assoc{"ok":false, "errMsg": "Can not create node, reference number already exists" }
									return ret
								end
								//save to db
								parentnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pPARENTID ) )
								String	sqlInsert = "insert into [PAWDDocNumbers] ( [FolderID], [FolderName], [NodeID], [Number], [FullNumber], [RegDate] ) "
								sqlInsert += "	values ( " + Str.String( node.pPARENTID ) 
								sqlInsert += ", N'" + parentnode.pName + "'"
								sqlInsert += ", " + Str.String( node.pID )
								sqlInsert += ", " + Str.String(manualRefNumberInt)
								sqlInsert += ", N'" + docNumberStr + "'"
								sqlInsert += ", '" + Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M" ) + "' ); "
								
								res = $SSCommon.Utils.execSQL( prgCtx, this, sqlInsert )
								if !res.ok
									ret =  Assoc{"ok":false, "errMsg": res.errMsg }
									return ret
								end
							end
						end
					end
				end
			end
			if( ret.ok )
				llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
				if( IsError( llnode ) )
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "data": "" }
				else
					nodeData = ( IsDefined( attrCurrentData ) ) ? attrCurrentData : llnode.NodeCategoriesGet( node )
					if( nodeData.OK )
						attrData			= nodeData.AttrData
						attrDefData			= nodeData.AttrData.fDefinitions
						Boolean				is_Error = false
						defineDocCategories	= nodeData.AttrData.AttrGroupList()
						for cat in defineDocCategories
							for attr in attrData.fData.( cat ).values[1]
								for attrDef in attrDefData.( cat ).Children
									if( attrDef.ID == attr.ID )
										if( attrDef.Type == $PAWDATTRIBUTES_String_Document_Number_Attr )
											Integer i
											if( IsFeature( attrDef, 'RenameDocument' ) && attrDef.RenameDocument && docNumberStr )
												doRename = true
											end
											for( i = 1; i<=Length( attrData.fData.( cat ).values[1].( attr.ID ).Values ); i+=1 )
												Integer L = Length( docNumberStr )
												if( attrDef.Length >= L )
													attrData.fData.( cat ).values[1].( attr.ID ).Values[i] = docNumberStr
												else
													is_Error = true
													ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.exceedsAttrLengthXLATEMsg] }
												end
											end
										end
									end
									if( is_Error )
										break
									end
								end
								if( is_Error )
									break
								end
							end
							if( is_Error )
								break
							end
						end			
						if( !is_Error )
							if( doRename )
								Dynamic l
								Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
								Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
								Assoc newNames
								if ( nodeRetInfo.ok == true && multilingualName.ok == true)
									for l in Assoc.Keys( multilingualName.names )
										newNames.( l ) = docNumberStr
									end
									updateNode = llnode.NodeRename( node, newNames )
								else
									updateNode = llnode.NodeRename( node, docNumberStr )
								end
							end
							if ( !IsDefined( updateNode ) || updateNode.OK  )
								updateNode = llnode.NodeCategoriesUpdate ( node, attrData )
								if ( updateNode.OK )
									ret = Assoc{"ok":true, "errMsg":"", "data":docNumberStr, "doRename": doRename }
								else
									ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
								end
							else
								ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
							end
						end
					else
						ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "data": "", "version": containerAttrNode.pVERSIONNUM }
					end
				end
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Can not get node by objID="+Str.String( objID ) }
		end		
		return ret
	end
	
	function Assoc	getProcurementContractsProfileCatSettings( Object prgCtx )
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'ProcurementContractsProfileCatSettings' )
	end
	
	function Assoc	getPermDocNumberingSettings( Object prgCtx )
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PermDocNumberingSettings' )
	end
	
	function Assoc	getSystemNameAttributeSettings( Object prgCtx )
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'SystemNameAttributeSettings' )
	end
	
	function Assoc	getAksPrcCopyBWPRSettings( Object prgCtx )
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'AksPrcCopyBWPRSettings' )
	end
	
	function Assoc	copyAttrsToChildFolders ( Object prgCtx, DAPINODE parentNode, Dynamic parentNodeData )
	
		String getChildFoldersSql = "select a.DataID from DTreeAncestors a " + \
									"inner join DTree t " + \
									"on a.DataID = t.DataID " + \
									"where a.AncestorID = :A1 and a.DataID <> :A2 and a.DataID > 0 and t.SubType = 0"
		
		Assoc res = $SSCommon.Utils.execSQL( prgCtx, this, getChildFoldersSql, true, { parentNode.pID, parentNode.pID} )
		if ( IsNotError( res ) && Length( res ) > 0 )
			
			Dynamic attrBWData = parentNodeData.AttrData
			Dynamic defineBWCategories = parentNodeData.AttrData.AttrGroupList()
			
			Dynamic resItem
			for resItem in res.data
				DAPINODE folderNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, DAPI.BY_DATAID, resItem.DataID )
				if( IsNotError( folderNode ) && IsDefined( folderNode ) )
					Assoc folderNodeClass = $Doctemplates.Util.GetClassificationNodesByNodeId( prgCtx, folderNode.pID, true )
					if( folderNodeClass.ok && Length(folderNodeClass.data) > 0)
						
						Dynamic cl
						List classificationList
						
						for cl in folderNodeClass.data
							classificationList = List.SetAdd( classificationList, cl.pID )
						end
						
						Dynamic llFoldernode = $LLIAPI.LLNodeSubsystem.GetItem( folderNode.pSubType )
						if( IsNotError( llFoldernode ) )
							
							Assoc attrsClassMap = $PAWDATTRIBUTES.Utils.GetAttrsClassMap( prgCtx, classificationList )
							if( attrsClassMap.ok )
										
								Assoc nodeFolderData = llFoldernode.NodeCategoriesGet( folderNode )
								if( IsNotError( nodeFolderData ))
											
									Boolean dataChange = false
									Dynamic attrFolderData = nodeFolderData.AttrData
									Dynamic defineFolderCategories  = nodeFolderData.AttrData.AttrGroupList()
									Dynamic wsCat, wsattr, setItem, mapItem, cat, attr
										
									for wsCat in defineBWCategories
										for wsattr in attrBWData.fData.( wsCat ).values[1]
											Integer WsCatID = wsCat[1]
											Integer WsAttrID = wsattr.ID
											Dynamic	WsAttrValues = wsattr.Values
											for setItem in Assoc.Keys( attrsClassMap.data )
												if(  setItem[1] == WsCatID && setItem[2] == WsAttrID )
													for mapItem in attrsClassMap.data.( setItem )
														Integer objAttrID = mapItem.ObjAttrID
														Integer objCatID = mapItem.ObjCatID
														for cat in defineFolderCategories
															if( cat[1] == objCatID )
																for attr in attrFolderData.fData.( cat ).values[1]
																	if( attr.ID == objAttrID )
																		attrFolderData.fData.( cat ).values[1].( attr.ID ).Values = WsAttrValues
																		dataChange = true
																	end
																end
															end
														end
													end	
												end
											end
										end
									end
									
									if( dataChange )
										llFoldernode.NodeCategoriesUpdate ( folderNode, attrFolderData )
									end
								end
							end
						end
					end
				end
			end
		end
		
		return Assoc{"ok":true, "errMsg": ""}
	end
	
	function Assoc	findParentWS ( Object prgCtx, DAPINODE node )
		Assoc ret = Assoc{"ok":false, "errMsg": "Business workspace does not found"}
		Dynamic		volume = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pVOLUMEID )
		if( IsNotError( volume ) && volume.pSUBTYPE == 848 )
			ret = Assoc{"ok":true, "data": volume, "errMsg": ""}
		end
		return	ret
	end
	
	function Assoc	GetAttrsClassMap( Object prgCtx, List classList )
		Assoc resData, ret = Assoc{"ok":false, "errMsg": "Attributes does not found"}
		Dynamic	item
		List	oldKey = {}
		String	sqlStr = "select * FROM [PAWDAttributesSAPAttrMapping] where [ClassID] in ( " + Str.Join( classList, "," ) + " ) order by [CatID], [AttrID], [ObjCatID], [ObjAttrID], [ClassID]"
		
		Assoc exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( exeRes.ok && Length( exeRes.data ) > 0 )
			for item in exeRes.data
				if( oldKey != {item.CatID, item.AttrID} )
					resData.( {item.CatID, item.AttrID} ) = {}
				end
				resData.( {item.CatID, item.AttrID} ) = List.setAdd( resData.( {item.CatID, item.AttrID} ), item ) 
				oldKey = {item.CatID, item.AttrID}
			end
			ret = Assoc{"ok":true, "errMsg": "", "data":resData}
		end
		return ret
	end
	
	function Assoc getUserGroups( Object prgCtx, Integer userId )
		Assoc	ret
		RecArray uData = UAPI.RightsListByID( prgCtx.fUSession.fSession, userId )
		Record	u
		Dynamic	cache
		cache = $LLIAPI.MemcachedUtil.GetValue( prgCtx,	"PAWDATTRIBUTES", "ROLES_" + Str.String( userId ) )
		if ( cache.ok == true ) && ( cache.found == true )
			ret = cache.value
		else 
			for u in uData
				if( u.ID > 0 )
					ret.( u.ID ) = Assoc{ "id": u.ID, "name":u.Name, "Type": u.Type }
				end
			end
			cache = $LLIAPI.MemcachedUtil.SetValue( prgCtx,	"PAWDATTRIBUTES", "ROLES_" + Str.String( userId ), ret, 5 )
		end
		return ret
	end
	
	public function Assoc getNodeClassifications(Object prgCtx, Integer nodeID, Boolean needParentClassification = False)
		
		Dynamic i, cache
		Assoc ret, exeRes
		String SQLstmt = ""
		Integer	userId = prgCtx.fUSession.fUserId
		ret.OK = TRUE
		ret.errMsg = Undefined
		ret.value = undefined
		
		cache = $LLIAPI.MemcachedUtil.GetValue( prgCtx,	"PAWDATTRIBUTES", "CLASSIFICATIONS_" + Str.String( userId ) + "_" + Str.String( nodeID ) )
		if ( cache.ok == true ) && ( cache.found == true )
			ret = cache.value
		else
			if needParentClassification
				SQLstmt += " select DTree.ParentID CID from LLClassify LLClassify " 
				SQLstmt += " INNER JOIN DTree on DTree.DataID = LLClassify.CID "
				SQLstmt += " WHERE LLClassify.ID = " + Str.String( nodeID ) 
				SQLstmt += " and LLClassify.UserClassified = 'true' and LLClassify.Status = 'accepted'"
			else
				SQLstmt += " select LLClassify.CID from LLClassify LLClassify " 
				SQLstmt += " WHERE LLClassify.ID = " + Str.String( nodeID ) 
				SQLstmt += " and LLClassify.UserClassified = 'true' and LLClassify.Status = 'accepted'"
			end	
			exeRes = $SSCommon.Utils.execSQL( prgCtx, this, SQLstmt )
			if !( exeRes.ok )
				ret.OK = false
				ret.errmsg = [SSCOMMON.ErrCanNotGetNodeClassifications] + " " + exeRes.errMsg
				ret.SQLstmt = SQLstmt
			else
				ret.value = {}
				for i in exeRes.data
					ret.value = {@ret.value, i.CID}
				end
			end	
			cache = $LLIAPI.MemcachedUtil.SetValue( prgCtx,	"PAWDATTRIBUTES", "CLASSIFICATIONS_" + Str.String( userId ) + "_" + Str.String( nodeID ), ret, 5 )
		end
		return ret
	end
	
	public function Assoc GetCategoriesList( Object prgCtx )
		
		Assoc				result
		Dynamic				dbResults
		String				sqlStr
							//, IgnoreRecycledStr = ''
		
		result.value = Undefined
		result.OK = true
		
		sqlStr =	"select DataID, Name from DTree where SubType=" + \
					Str.ValueToString( $ApplTypeCategory ) + \
					" order by [Name] asc"	
		dbResults = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if ( dbResults.ok && Length( dbResults.data ) >  0 )
			result.value = dbResults.data
		else
			if IsError( dbResults )
				result.OK = FALSE
		  		result.ErrMsg = [PAWD_NOTIFICATIONS.ERRCANNOTCATEGORYLIST]
	  		end
		end	
		
		return result
	end
	
	function Assoc getVisModeData( Object prgCtx, Dynamic request, Dynamic data, Assoc parent, Assoc attr, Dynamic value, String fieldName, Boolean readOnly )
		Assoc	ret = Assoc{}
		Dynamic	checkVal, role, classItem, uGr, settingsForRoles, settingsForClass
		Integer	currentUserID = prgCtx.fUSession.fUserId
		Boolean	isVisible = true, isAvailable = !( ( readOnly ) || ( IsFeature( attr, 'ReadOnly' ) && attr.ReadOnly ) )
		List 	assignedClass = {}
		
		Boolean isAdmin = $RECMANSECURITY.Utils.IsAdminUser( prgCtx )
		if( !isAdmin )
			if( !( IsFeature( request, 'objAction' ) && request.objAction == 'EditTemplate' ) ) //Category edit
				if ( attr.settingsClassIsActive && IsFeature( attr,'settingsForClass') && attr.settingsForClass )
					settingsForClass = Web.fromJSON( attr.settingsForClass )
					if( isFeature( request, 'cacheID' ) && request.cacheID ) // for example ( wizard request )
						checkVal = $LLIApi.CacheUtil.Load( prgCtx, request.cacheID )
						if( checkVal.ok && isFeature( checkVal.objectValue, 'CLASS_ID_List' ) )
							assignedClass = Str.StringToValue( checkVal.objectValue.CLASS_ID_List )
						else
							checkVal = $PAWDATTRIBUTES.Utils.getNodeClassifications( prgCtx, request.objID )
							if( checkVal.OK && Length( checkVal.value ) > 0 )
								assignedClass = checkVal.value
							end
						end
					elseif( isFeature( request, 'objId' ) )
						checkVal = $PAWDATTRIBUTES.Utils.getNodeClassifications( prgCtx, request.objID )
						if( checkVal.OK && Length( checkVal.value ) > 0 )
							assignedClass = checkVal.value
						end
					end
					if( length( assignedClass ) > 0 )
						for classItem in settingsForClass
							if( ( classItem.classId in assignedClass ) > 0 )
								if( isVisible )
									isVisible = !classItem.isInvisible
								end
								if( isAvailable )
									isAvailable = !classItem.isInavailable
								end
							end
						end
					end
				end
				if( isVisible )
					if ( attr.settingsRoleIsActive && IsFeature( attr,'settingsForRoles') && attr.settingsForRoles )
						uGr = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx, currentUserID )
						settingsForRoles = Web.fromJSON( attr.settingsForRoles )
						for role in settingsForRoles
							if( IsFeature( uGr, role.roleId ) && uGr.( role.roleId ) )
								if( isVisible )
									isVisible = !role.isInvisible
								end
								if( isAvailable )
									isAvailable = !role.isInavailable
								end
							end
						end
					end
				end
			end
		else
			ret = Assoc{ "visible":true, "available":true }
		end
		ret = Assoc{ "visible":isVisible, "available":isAvailable }
		return	ret
	end
	
	public function Assoc getSystemTypes()
			
		Dynamic	llnode, WebNode, llNodes = $LLIApi.LLNodeSubsystem.GetItems()
		Assoc	types
		for llnode in llNodes
			WebNode = $WebNode.WebNodes.GetItem(llnode.fSubType)
			types.(llnode.fSubType) = Assoc.CreateAssoc()
			types.(llnode.fSubType).name = llnode.fName
			types.(llnode.fSubType).subtype = llnode.fSubType
			types.(llnode.fSubType).gif = WebNode.fGIF
			types.(llnode.fSubType).RootNodeID = undefined
		end
		return types
	end
	
	public function Assoc GeneraneNextDocNumber( Object prgCtx, DAPINODE node )
		Assoc res, ret = Assoc{"ok":false, "errMsg": "Can not find parend node for objID = " + Str.String( node.pID ), "data": "" }
		DAPINODE parent = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pPARENTID )
		Integer parentID, initNumber = 1
		String	sqlGetNext, sqlGetInitNum, parentName, 
				SqlStrDateNow = Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M" )
		
		if( IsNotError( parent ) )
			parentID = parent.pID
			parentName = parent.pName
			sqlGetInitNum = "select [InitNumber] from [PAWDRegNumberRules] where [FolderID] = " + Str.String( parentID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetInitNum )
			if( res.ok && Length( res.data ) > 0 )
				initNumber = res.data[1].initNumber
			end
			sqlGetNext = "SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL REPEATABLE READ BEGIN TRANSACTION "
			sqlGetNext += " declare @maxNum [bigint]; "  
			sqlGetNext += " UPDATE regNumBlock SET DateTime = SYSDATETIMEOFFSET(); "
			sqlGetNext += " set  @maxNum = ( select top 1 [Number] from [PAWDDocNumbers] where [FolderID]=" + Str.String( parentID ) + " order by [Number] desc ) "
			sqlGetNext += " merge [PAWDDocNumbers] as target "
			sqlGetNext += "	using (select " + Str.String( parentID ) + " as FolderID, " + Str.String( node.pID )+ " as NodeID ) as source "
			sqlGetNext += "	on ( target.FolderID = source.FolderID and target.NodeID = source.NodeID ) "
			sqlGetNext += "	when matched then update set Number = ( select case when  @maxNum >= 1 then @maxNum else " + Str.String( initNumber - 1 ) + " end ) + 1 "
			sqlGetNext += "	when not matched then insert ( [FolderID], [FolderName], [NodeID], [Number], [FullNumber], [RegDate] ) "
			sqlGetNext += "	values ( " + Str.String( parentID ) + ", N'" + parentName + "', " + Str.String( node.pID ) + ", ( select case when  @maxNum >= 1 then @maxNum else " + Str.String( initNumber - 1 ) + " end  + 1 ), '', '" + SqlStrDateNow + "' ); "
			sqlGetNext += "	select * from [PAWDDocNumbers] where [FolderID]=" + Str.String( parentID ) + " and [NodeID]=" + Str.String( node.pID )
			sqlGetNext += " COMMIT TRANSACTION;" 
			ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlGetNext, false )
		end
		return ret
	end
	
	public function Assoc ParseCategory(Dynamic allCatData)
		Integer i
		Assoc   retVal
		Assoc   categoryDefinition, categoryData, attrValue, attrDef
		
		for (i = 1; i <= length(allCatData.fDefinitions); i+=1)
			
			categoryDefinition = allCatData.fDefinitions[i]
			categoryData = allCatData.fData[i]
			
			for attrValue in categoryData.Values[1]
				if (length(attrValue.Values) == 1 && attrValue.Values[1] != undefined)
					for attrDef in categoryDefinition.Children
						if (attrDef.ID == attrValue.ID)
							retVal.(attrDef.DisplayName) = attrValue.Values[1]
						end
					end
				end
			end
		end	
		return retVal
	end
	
	function Assoc XRefsForFacetAndColumn( Object prgCtx, Integer DataID, Integer ExceptDataID = undefined )
		
		Assoc 		retVal, exeRes, row
		String		errMsg, sqlStr, allXrefStr
		Boolean 	ok = TRUE
		List		allXRefList 
		Dynamic		item
		
		sqlStr = "SELECT DISTINCT a.DataID as DataID, a.XDataID as XDataID, b.Name as Name, b.SubType as Type FROM RM_DocXRef a, DTree b WHERE b.DataID = a.XDataID  AND a.DataID =:A1"
		exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, FALSE, {DataID} )
		if ( !exeRes.ok  )
			ok = false
			errMsg = [RECMAN_ERRORS.ErrorRetrievingCrossReferences]
		end
		if ( ok )
			for item in exeRes.data
				if IsDefined( ExceptDataID ) && ExceptDataID == item.XDataID
					continue
				end
				row = Assoc.CreateAssoc()
				row.XDataID = item.XDataID
				row.Name = item.Name
				row.Type = item.Type
				allXRefList = List.SetAdd( allXRefList , row )
			end
			allXRefStr = Web.ToJSON(allXRefList)
		end
		retVal.allXRefList = allXRefList
		retVal.allXRefStr = allXRefStr[1:4000]
		retVal.ok = ok
		retVal.errMsg = errMsg
		return retVal
	end
	
	function Assoc getAttrValue ( Object prgCtx, Integer dataID, Integer DefID, Integer AttrID )
		
		Dynamic	rec, value
		String	sqlStr
		Assoc	retVal, exeRes
		
		retVal.ok     = TRUE
		retVal.errMsg = UNDEFINED
		retVal.value  = UNDEFINED
		
		//sqlStr = "select * from LLAttrData where ID = :A1 and DefID = :A2 and AttrID = :A3 "
		
		sqlStr =	"SELECT  l.*	FROM LLAttrData l" + \
					" INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v" + \
					" FROM LLAttrData l2" + \
					" GROUP BY l2.ID) mrev" + \
					" ON l.ID = mrev.ID AND l.VerNum = mrev.v" + \
					" WHERE l.ID = %1 AND l.DefID = %2 AND l.AttrID = %3"
		sqlStr = str.format( sqlStr, dataID, DefID, AttrID )
		exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, FALSE )
		if ( exeRes.ok  )
			retVal.value = {}
			for rec in exeRes.data
				if IsDefined( rec.ValInt )
					value = rec.ValInt
				elseif IsDefined( rec.ValReal )
					value = rec.ValReal
				elseif IsDefined( rec.ValDate )
					value = rec.ValDate
				elseif IsDefined( rec.ValStr )
					value = rec.ValStr
				elseif IsDefined( rec.ValLong )
					value = rec.ValLong
				else
					value = UNDEFINED
				end
				retVal.value = { @retVal.value, value }
			end
		else
			retVal.ok     = FALSE
			retVal.errMsg = "getAttrValue: SQL Error"
		end
		return retVal
	end
	
	function Assoc getRelatedByDataID ( Object prgCtx, Dynamic dataID, Integer mainClass, Integer childClass, String mainAttr, String childAttr )
		
		Dynamic 	pNode, lNode, cl, classif, rec
		Assoc    	retVal, exeRes
		List   	 	mainIDs, childIDs
		Boolean 	isMain = FALSE, isChild = FALSE
		String  	sqlStr
		
		retVal.ok     = TRUE
		retVal.errMsg = UNDEFINED
		retVal.value  = UNDEFINED	
		
		pNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, dataID )
		if IsNotError( pNode ) && IsDefined( pNode )
			classif = $Doctemplates.Util.GetClassifications( prgCtx, pNode, TRUE )
			if ( classif.ok )
				for cl in classif.data
					if ( cl.pID == mainClass )
						isMain = TRUE
					end
				end
			end
		end
		if (isMain)
			// find all child nodes
			sqlStr = "SELECT DISTINCT att.ID as ID FROM LLAttrData att WHERE att.EntryNum = 1 and att.DefID = :A1 and att.AttrID = :A2 " + \
			         "and att.ValStr in (select ValStr FROM LLAttrData where ID = :A3 AND DefID = :A4 AND AttrID = :A5) "
			
			mainIDs = Str.Elements( mainAttr, "_" )
			childIDs = Str.Elements( childAttr, "_" )
			
			exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, FALSE, {Str.StringToValue(childIDs[2]), 
													   						Str.StringToValue(childIDs[3]),
																		    pNode.pID,
																		    Str.StringToValue(mainIDs[2]),
																		    Str.StringToValue(mainIDs[3])
																		   } )
			if ( exeRes.ok  )				
				retVal.value = {}			
				for rec in exeRes.data
					isChild = FALSE					
					lNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, rec.ID )
					if IsNotError( lNode ) && IsDefined( lNode )
						classif = $Doctemplates.Util.GetClassifications( prgCtx, lNode, TRUE )
						if ( classif.ok )
							for cl in classif.data
								if ( cl.pID == childClass )
									isChild = TRUE
								end
							end
						end
					end
					if (isChild)
						retVal.value = List.SetAdd( retVal.value, rec.ID )
					end
				end
			else
				retVal.ok     = FALSE
				retVal.errMsg = "getRelatedByDataID: SQL Error"
			end	
		end	
		return retVal
	end
	
	function Assoc getRelatedByAttr ( Object prgCtx, Dynamic newValue, Integer childClass, String mainAttr, String childAttr )
		
		Dynamic 	lNode, cl, classif, rec
		Assoc    	retVal, exeRes
		List   	    childIDs
		Boolean 	isChild = FALSE
		String  	sqlStr
		
		retVal.ok     = TRUE
		retVal.errMsg = UNDEFINED
		retVal.value  = UNDEFINED
		
		// find all child nodes
		sqlStr = "SELECT DISTINCT att.ID as ID FROM LLAttrData att WHERE att.EntryNum = 1 and att.DefID = :A1 and att.AttrID = :A2 " + \
		         "and att.ValStr = :A3 "
			
		childIDs = Str.Elements( childAttr, "_" )
	
		exeRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, FALSE, {Str.StringToValue(childIDs[2]), 
																	    Str.StringToValue(childIDs[3]),
																	    newValue
																	   } )
		if ( exeRes.ok )
			retVal.value = {}
			for rec in exeRes.data
				isChild = FALSE
				lNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, rec.ID )
				if IsNotError( lNode ) && IsDefined( lNode )
					classif = $Doctemplates.Util.GetClassifications( prgCtx, lNode, TRUE )
					if ( classif.ok )
						for cl in classif.data
							if ( cl.pID == childClass )
								isChild = TRUE
							end
						end
					end
				end
				if (isChild)
					retVal.value = List.SetAdd( retVal.value, rec.ID )
				end
			end
		else
			retVal.ok = FALSE
			retVal.errMsg = "getRelatedByAttr: SQL Error"
		end
		return retVal
	end
	
	public function Boolean isDocumentCON ( Object prgCtx, Dynamic docNode )
		Dynamic 	cRet, cl, clssif
		
		if IsNotError( docNode ) && IsDefined( docNode )
			if ( docNode.pSubType <>  848 )
				return FALSE
			else
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				if IsNotError( cRet ) && IsDefined( cRet )
					if IsFeature( cRet, 'classCON' ) && IsDefined( cRet.classCON )
						clssif = $Doctemplates.Util.GetClassifications( prgCtx, docNode, TRUE )
						if ( clssif.ok )
							for cl in clssif.data
								if ( cl.pID == cRet.classCON )
									return TRUE
								end
							end
						end
					end
				end
			end
		end
		return FALSE
	end
	
	public function Boolean isDocumentCOC ( Object prgCtx, Dynamic docNode )
		Dynamic 	cRet, cl, clssif
		
		if IsNotError( docNode ) && IsDefined( docNode )
			if ( docNode.pSubType <>  848 )
				return FALSE
			else
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				if IsNotError( cRet ) && IsDefined( cRet )
					if IsFeature( cRet, 'classCOC' ) && IsDefined( cRet.classCOC )
						clssif = $Doctemplates.Util.GetClassifications( prgCtx, docNode, TRUE )
						if ( clssif.ok )
							for cl in clssif.data
								if ( cl.pID == cRet.classCOC )
									return TRUE
								end
							end
						end
					end
				end
			end
		end
		return FALSE
	end
	
	public function Boolean isDocumentPOC ( Object prgCtx, Dynamic docNode )
		Dynamic 	cRet, cl, clssif
		
		if IsNotError( docNode ) && IsDefined( docNode )
			if ( docNode.pSubType <>  848 )
				return FALSE
			else
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				if IsNotError( cRet ) && IsDefined( cRet )
					if IsFeature( cRet, 'classPOC' ) && IsDefined( cRet.classPOC )
						clssif = $Doctemplates.Util.GetClassifications( prgCtx, docNode, TRUE )
						if ( clssif.ok )
							for cl in clssif.data
								if ( cl.pID == cRet.classPOC )
									return TRUE
								end
							end
						end
					end
				end
			end
		end
		return FALSE
	end
	
	public function Assoc IsNodeInProcurementCNP( Object prgCtx, DAPINODE node)
		
		Assoc rtnVal
		rtnVal.ok = false
		rtnVal.OwnerNodeId = Undefined
		
		Dynamic procurementCatId = Undefined
		Dynamic settings = $PAWDATTRIBUTES.Utils.getAksPrcCopyBWPRSettings( prgCtx )
			
		if (isFeature( settings, 'permitedCategory' ))
			procurementCatId = settings.permitedCategory
		end
		
		if( IsDefined(procurementCatId) )
			
			String sqlStr = "select distinct t.DataID from DTreeAncestors a" +
							" left join DTree t" +
							" on a.AncestorID = t.DataID" +
							" left join LLAttrData ll" +
							" on t.DataID = ll.ID" +
							" where a.DataID = :A1" +
							" and t.SubType in (0, 848)" +
							" and ll.DefID = :A2"
		
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {node.pID, procurementCatId} )
			
			if ( res.ok && Length( res.data ) > 0 )
				rtnVal.ok = true
				rtnVal.OwnerNodeId = res.data[ 1 ].DataID
			end
		end
		
		return rtnVal
		
	end
	
	public function DAPINODE GetDFInProcurementCNP( Object prgCtx, Integer ownerId, Dynamic procurementSettings = Undefined )
		
		if(IsUndefined(procurementSettings))
			procurementSettings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
		end

		if ( IsDefined( procurementSettings ) && !IsError( procurementSettings ) )
			
			String sqlStr = "select t.DataID from DTreeAncestors a" +
							" left join DTreeCore t" +
							" on a.DataID = t.DataID" +
							" left join LLClassify c" +
							" on a.DataID = c.ID" +
							" where a.AncestorID = :A1" +
							" and t.SubType = 144" +
							" and c.CID = :A2" +
							" and c.Status = 'accepted'" + 
							" and t.Deleted <> 1"
		
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {ownerId, procurementSettings.ContractDistributionAdministrationICPClass} )
		
			if ( res.ok && Length( res.data ) > 0 )
				return DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[ 1 ].DataID )
			end
			
		end
		
		return Undefined
		
	end
	
	/*	Created: 20.05.2018,	Last modified: 20.05.2018
	*	Purpose: Returns a list of fields in the category form.
	*	Parameters:	<prgCtx> - program context
	*				<attrData> - attribute data
	*	Return: Success Assoc with keys - attrs numbers and lists of field names 
	*	Remark: <Currently supports only single level of nesting for sets>
	*/
	public function Assoc GetAttrsFieldNames(Object prgCtx, Assoc attrData, Integer catID = Undefined)
			Assoc retVal
			retVal.ok = false
			retVal.errMsg = Undefined
			retVal.value = Assoc.CreateAssoc()
			Dynamic categoryKey, attr
			for categoryKey in Assoc.Keys(attrData) //may be more then one category
				for attr in attrData.(categoryKey).Values[1]
					//echo(Str.String(attr))
					if Assoc.IsKey(attr, "ID")
						retVal.value.(attr.ID) = {}
						Integer i
						for (i = 1; i <= Length(attr.Values); i +=1)
							if Type(attr.Values[i]) == Assoc.AssocType	//into set
								Dynamic innerSetKey
								for innerSetKey in Assoc.Keys(attr.Values[i])
									if Assoc.IsKey(attr.Values[i].(innerSetKey), "ID")
										if IsUndefined(retVal.value.(attr.Values[i].(innerSetKey).ID))
											retVal.value.(attr.Values[i].(innerSetKey).ID) = {}
										end
										Integer j
										for (j = 1; j <= Length(attr.Values[i].(innerSetKey).Values); j +=1)
											retVal.value.(attr.Values[i].(innerSetKey).ID) = {@retVal.value.(attr.Values[i].(innerSetKey).ID), \
																				'_1_1_' + Str.String(attr.ID) + \
																				'_' + Str.String(i) + \
																				'_' + Str.String(attr.Values[i].(innerSetKey).ID) + \
																				'_' + Str.String(j)}
										end
									end
								end
							else
								retVal.value.(attr.ID) = {@retVal.value.(attr.ID), \
															'_1_1_' + Str.String(attr.ID) + \
															'_' + Str.String(i)}
							end
						end
					end
				end
			end
			retVal.ok = true
			return retVal
	end
	
	/*	Created: 20.05.2018,	Last modified: 20.05.2018
	*	Purpose: Need for parsing Calculated Pattern in custom attribute PAWD ( RealCalculated: Field ) 
	*	Parameters:	<template> - string template
	*	Return: list of used attrs 
	*	Remark: Sprit input string in format '({12}+{5})/{36}' to list of elements {'{12}','{5}','{36}'}
	*/
	public function List ParseTemplate(String template)
		List retVal = {}
		List input = {}
		input = Str.Elements(template, "{")
		String item
		for item in input
			if (IsDefined(Str.Locate(item, "}")))
				retVal = {@retVal, Str.StringToInteger(item[1:Str.Locate(item, "}")-1])}
			end
		end
		return retVal
	end
	
end
