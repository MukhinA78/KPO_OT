package PAWDPATCHES::OverrideObjects

public object SearchBroker inherits PAWDPATCHES::OverrideObjects::Patch
	private object SearchBroker = WEBSBROKER::#'SBroker WebNode'#
	
	override Script Action-Test
		function Void Test(Dynamic		parm )
			Assoc   result
			// ------------------------------11111111111111

			Object  prgCtx = parm.prgCtx
			Dynamic response = parm.response		//	Response object.
			Dynamic request = parm.request			//	Request object.


			result.ok = TRUE

			if ( IsFeature( request, 'template' ) )

				result = $WebSBroker.TemplateUtil.ValidateTemplate( request, Str.StringToValue( request.template ) )

			end

			if ( result.ok )

				// Get the template
				result = $WebSbroker.TemplateUtil.GetAdminTemplateNode( prgCtx, request.adminUserTemplateSelected )

				if ( result.ok )

					// Save the template ID
					response.data.templateID = result.queryNode.pID

					result.queryTemplate.template.adminTemplate = result.adminTemplate

					// Common search prompt function
					._SearchPrompt(
						prgCtx,
						request,
						response,
						result.queryTemplate.dspOptsForm,
						result.queryTemplate.template )

				else

					response.Error.message = result.errMsg

				end

			else

				response.Error.message = result.errMsg

			end

		end



	endscript
	
	public function New()
		
		Dynamic _new = OS.NewTemp( this )
		.WrapNewScript ( .SearchBroker, 'Action-Test', .('Action-Test') )
		
		return _new
	end
end