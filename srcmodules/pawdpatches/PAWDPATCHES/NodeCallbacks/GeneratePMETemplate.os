package PAWDPATCHES::NodeCallbacks

public object GeneratePMETemplate inherits PAWDPATCHES::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List fApplTypes = {144};
	/**
		* Called after a node is created.  Allows for customized changes to occur. 
		* 
		* To access multilingual metadata you need to access node.pMultilingual which 
		* is a RecArray in the following format:
		* 	LanguageCode	- a string representing the Language code in the format xx_yyy (eg. en_US)
		* 	Name			- the name corresponding to the Language code
		* 	DComment		- the description corresponding to the Language code
		*
		* @param {Object} dapiCtx
		* @param {DAPINODE} node
		* @param {Assoc} createInfo
		* @param {Dynamic} context
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*
		*/
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal, ret
		String		errMsg
		Dynamic		apiError, cRet, clssif , cl
		
		Boolean		ok = TRUE, go = TRUE
		
		$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM", Date.Tick() );
		//-----------Is this post-award object---------------------------------------------------------
		$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_Get_PAWDGLOBALSETTINGS", Date.Tick() );
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )		
		$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_Get_PAWDGLOBALSETTINGS", Date.Tick() );
		
		if IsNotError( cRet ) && IsDefined( cRet )
			
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
			
				$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_Get_Classifications", Date.Tick() );
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, TRUE )
				$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_Get_Classifications", Date.Tick() );
				
				if ( clssif.ok )
					for cl in clssif.data
						if ( cl.pID == cRet.classMain )
							go = FALSE
						end
					end
				end
			end
		end
		//---------------------------------------------------------------------------------------------
		
		if ( go == TRUE )
			
			if IsDefined(createInfo.request) && IsFeature( createInfo.request, "creationType" ) && IsDefined( createInfo.request.creationType ) && createInfo.request.creationType=="New"
				
				/* add 19.05.2017 by voropaevm */
				/* we need a consistent calling methods, you first update is complete number, then generate the document
				*  the same code is executed in TLDOCNUMBERING.NodeCallbacks.CBCreate()
				*/
				ret = $TLDOCNUMBERING.Utils.UpdateCompleteNumbersAndRenameNode(dapiCtx, node, createInfo, context)
				if ( !ret.Ok )
						rtnVal.Ok = False
						rtnVal.ErrMsg = ret.ErrMsg
						return rtnVal
				end	
				/* end */
				
				$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_generateTemplateDocPME", Date.Tick() );
				ret = $SSCOMMON.TemplateUtils.generateTemplateDocPME( dapiCtx.fprgCtx, node, createInfo, context ) //Generate Post-Award template
				if( !ret.ok )
					ok = false
					errMsg = ret.errMsg
				end
				$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM_generateTemplateDocPME", Date.Tick() );
			end
		end
		
		$PAWDPATCHES.PerformanceUtils.PerformanceTestJSON( "PAWDPATCHES_CB_GeneratePMETemplate_SUM", Date.Tick() );
		
		String strPerformanceResult = $PAWDPATCHES.PerformanceUtils.PerformanceResultToString();
		
		echo( "!!!!!!!!!!!! <<<<<<<<<<<<<<< PAWDPATCHES_CB_GeneratePMETemplate : ", strPerformanceResult, " >>>>>>>>>>>>>>> !!!!!!!!!!!!" );
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end