package KPODDM::RequestHandlers

public object RequestHandlerBase inherits WEBLL::LLRequestHandler
	override string fFuncPrefix = 'kpoddm'
	override boolean fEnabled = false

	public assoc params
	public assoc request

	public dynamic prgCtx
	public dynamic paramsDef
	public boolean serviceRH = false

	override function Dynamic Execute( dynamic ctxIn, dynamic ctxOut, record request )
		.prgCtx	= .PrgSession()
		.request = Assoc.FromRecord(request)

		assoc res = .validateParams()
		if !res.ok
			goto ret
		end

		res = ._Execute()
		ret:
		if .serviceRH
			._AuditRH(.prgCtx, request.func, .params, res)
		end
		return .result( ctxIn, ctxOut, res )
	end

	private function assoc _Execute()
		return $KPODDM.ok()
	end
	
	private function assoc _AuditRH(object prgCtx, string rhName, assoc params, assoc res)
		object auditEvent = $LLIAPI.AuditSubsystem.GetItem($AuditRunServiceRequestHandler)

		if IsUndefined(auditEvent) || !auditEvent.fEnabledToAudit
			return $KPODDM.ok()
		end
		string serverName = $KPODDM.getServerName(),
		value1 = Str.Format('%1 (%2): %3', rhName, serverName, Str.Format('Execution result: %1', res.ok ? 'ok':res.errMsg)),
		key
		list value2
		for key in Assoc.Keys(params)
			string midVal = Str.Format('%1 : %2',key, params.(key))
			value2 = {@value2, midVal}
		end					  
		res = $LLIAPI.AuditSubsystem.Audit(
			$AuditRunServiceRequestHandler, 						// auditID = 7011
			prgCtx, 												// prgCtx
			undefined, 												// dataID
			undefined, 												// subType
			prgCtx.getUserId(), 									// userID
			value1, 												// value1
			Str.Format('%1',value2),								// value2
			undefined												// valueKey
		)
		if !res.ok
			$KPODDM.logger.logError("[_AuditRH] Failed to save audit for rh <%1> with error %2 ", rhName, res.errMsg)
			return res
		end

		return $KPODDM.ok()
	end

	public function dynamic result( dynamic ctxIn, dynamic ctxOut, assoc result )
		return result.ok ? undefined : .setError( result.errMsg )
	end

	public function dynamic setError(string errMsg = undefined)
		.fError = isDefined(errMsg) ? errMsg : 'Error'
		return undefined
	end

	override function void Setup( dynamic ctxIn, dynamic ctxOut, record r )
		.fCtxIn = ctxIn
		.fCtxOut = ctxOut
		.fArgs = r
		.fHTMLData = this

		string templateName = isDefined( .fHTMLFile ) ? .fHTMLFile : .fHTMLLetter + .fName + '.html'

		.fHTMLFile = Str.Lower( templateName )
		.paramsDef = RecArray.create({'name','type','required'})
		.params = assoc{}
	end

	public function assoc validateParams()
		._defineParams()

		record param
		for param in .paramsDef
			string paramName = param.name
			if !Assoc.isKey(.request, paramName) or isUndefined(.request.(paramName))
				if param.required
					return $KPODDM.err('Argument "%1" is required.', paramName)
				end
				.params.(paramName) = undefined
				continue
			end

			dynamic value = .request.(paramName), parsedValue

			switch param.type
				case StringType
					.params.(paramName) = value
				end
				case IntegerType
					.params.(paramName) = Str.StringToInteger(value)
				end
				case BooleanType
					.params.(paramName) = Str.StringToValue(value)
				end
				case DateType
					.params.(paramName) = $KPODDM.DataUtils.stringToDate(value)
				end
				case ListType
					parsedValue = $KPODDM.fromJSON(value)
					if $KPODDM.isList(parsedValue)
						value = parsedValue
					elseif $KPODDM.isEmpty(parsedValue) and $KPODDM.isString(value)
						value = Str.elements(value, ',')
					else
						value = parsedValue
					end
					.params.(paramName) = value
				end
				case DynamicType
					parsedValue = $KPODDM.fromJSON(value)
					if $KPODDM.isEmpty(parsedValue)
						value = $KPODDM.isString(value) ? value : Str.StringToValue(value)
					else
						value = parsedValue
					end
					.params.(paramName) = value
				end
				default
					.params.(paramName) = $KPODDM.fromJSON(value)
				end
			end
		end

		return ._validateParams()
	end

	public function assoc _validateParams()
		return $KPODDM.ok()
	end

	public function void _defineParams()
		//should be overrided like
		//RecArray.AddRecord(.paramsDef, {'intParam', IntegerType, true})
		//RecArray.AddRecord(.paramsDef, {'listParam', ListType, true})
		//or using .addParam('objectType', IntegerType, true)
		//such types as list or assoc would be converted in json object
		//third boolean param means 'required'
	end

	public function assoc getParams()
		.paramsDef = RecArray.create({'name','type','required'})
		._defineParams()
		return $KPODDM.ok(.paramsDef)
	end

	public function addParam(string paramName, integer paramType, boolean required)
		RecArray.AddRecord(.paramsDef, {paramName, paramType, required})
	end
end