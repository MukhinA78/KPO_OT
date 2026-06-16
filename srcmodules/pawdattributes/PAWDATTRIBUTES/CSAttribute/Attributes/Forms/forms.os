package PAWDATTRIBUTES::CSAttribute::Attributes::Forms

public object forms inherits RESTIMPL::RestAPIs::forms
	
	override	Boolean	fEnabled = true
	
	/**
	 * This method will create an Alpaca form.
	 *
	 * @param {ObjRef} prgCtx            The program session object
	 * @param {Assoc} info               The form info
	 * @param {Dynamic} data             The form data
	 * @param {Assoc} options            The form options
	 * @param {Assoc} schema             The form schema
	 * @param {Assoc} context            Any extra information that may be needed by the callback
	 *
	 * @return {Assoc} 
	 * @returnFeature {Dynamic} data     Alpaca form data
	 * @returnFeature {Assoc} options    Alpaca form options
	 * @returnFeature {Assoc} schema     Alpaca form schema
	 */
	override function Assoc _RecurseForm(
		ObjRef		prgCtx,
		Assoc		info,
		Dynamic		data		= Undefined,
		Assoc		options		= Assoc.CreateAssoc(),
		Assoc		schema		= Assoc.CreateAssoc(),
		Assoc		context		= Assoc.CreateAssoc())

		assoc form = super._RecurseForm(
			prgCtx,
			info,
			data,
			options,
			schema,
			context)
			
		return form
	end
end
