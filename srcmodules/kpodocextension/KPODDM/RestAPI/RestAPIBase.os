package KPODDM::RestAPI

public object RestAPIBase inherits RESTIMPL::RestAPIs2
	override string fResource = 'ddm'
	override boolean fEnabled = false

	public integer statusCodeInternalServerError = 500 //Server Error: The server encountered an unexpected condition that prevented it from fulfilling the request

	public assoc params
	public dynamic paramsDef
	public boolean jsonNoChange = false
	public boolean jsonCompressSpaces = true

	override function ObjRef Constructor(ObjRef prgCtx, Record request, Assoc envelope)
		ObjRef restAPIObj = OS.NewTemp(this)

		restAPIObj.fPrgCtx = prgCtx
		restAPIObj.fRequest = request
		restAPIObj.fEnvelope = envelope
		restAPIObj.fExpandCache = Assoc.CreateAssoc()

		restAPIObj.paramsDef = RecArray.create({'name', 'type', 'required'})
		restAPIObj._defineParams()

		restAPIObj.params = assoc{}
		return restAPIObj
	end

	/**
		* This method is the entry point to the object
		*
		* NOTE: This method should not be overridden.
		*
		* To set the prototypes to check against the envelope, override GetPrototypes
		* To execute the REST API action, override SubclassExecute
		*/
	override function void Execute()
		//
		// Execute the action.
		//
		this.SubclassExecute( this )

		//
		// Format and filter the results
		//
		if ( !this.HasError() && IsDefined( this.fResult ) )
			this.SubclassExecutePost()
		end
	end

	override function void subclassExecute(ObjRef self)
		assoc res = .validateParams()
		if !res.ok
			.result(res)
			return
		end

		res = .subExecute()
		.result(res)
	end
	
	override function List GetPrototypes()
		List	prototypes
		// Get the parent's prototypes
		// prototypes = super.GetPrototypes()
		// Add object-specific prototypes (ee $WEBDSP.PrototypePkg.Documentation)
		// prototypes = { @prototypes, {} }
		return prototypes
	end

	public function assoc subExecute()
		assoc res = ._Execute()
		return ._PostExecute(res)
	end

	public function assoc _Execute()
		return $KPODDM.ok()
	end
	
	public function assoc _PostExecute(assoc res)
		return res
	end

	public function dynamic result(assoc res)
		if !res.ok
			.setError(res.errMsg, res.errDetail, .statusCodeInternalServerError)
		end

		.fResult = res.value
		return undefined
	end

	public function assoc validateParams()
		record param
		for param in .paramsDef
			string paramName = param.name
			if !Assoc.isKey(.fEnvelope, paramName) or isUndefined(.fEnvelope.(paramName))
				if param.required
					return $KPODDM.err([KPODDM_ERROR.ArgumentRequired], {paramName})
				end
				.params.(paramName) = undefined
				continue
			end

			dynamic value = .fEnvelope.(paramName), parsedValue
			switch param.type
				case StringType
					if $KPODDM.isList(value)
						return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {paramName, "String"})
					end
					.params.(paramName) = value
				end
				case IntegerType
					if $KPODDM.isList(value)
						return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {paramName, "Integer"})
					end
					.params.(paramName) = Str.StringToInteger(value)
				end
				case BooleanType
					if $KPODDM.isList(value)
						return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {paramName, "Boolean"})
					end
					.params.(paramName) = Str.StringToValue(value)
				end
				case DateType
					if $KPODDM.isList(value)
						return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {paramName, "Date"})
					end
					.params.(paramName) = $KPODDM.DataUtils.stringToDate(value)
				end
				case ListType
					parsedValue = $KPODDM.fromJSON(value, .getJSONNoChange(), .getJSONCompressSpaces())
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
					parsedValue = $KPODDM.fromJSON(value, .getJSONNoChange(), .getJSONCompressSpaces())
					if $KPODDM.isEmpty(parsedValue)
						value = $KPODDM.isString(value) ? value : Str.StringToValue(value)
					else
						value = parsedValue
					end
					.params.(paramName) = value
				end
				default
					.params.(paramName) = $KPODDM.fromJSON(value, .getJSONNoChange(), .getJSONCompressSpaces())
				end
			end
		end

		return ._validateParams()
	end

	public function assoc _validateParams()
		return $KPODDM.ok()
	end

	public function _defineParams()
		//should be overrided like
		//RecArray.AddRecord(self.paramsDef, {'intParam', IntegerType, true})
		//RecArray.AddRecord(self.paramsDef, {'listParam', ListType, true})
		//such types as list or assoc would be converted in json object
		//third boolean param means 'required'
	end

	public function boolean getJSONNoChange()
		if isUndefined(.jsonNoChange)
			.jsonNoChange = false
		end
		return .jsonNoChange
	end

	public function boolean getJSONCompressSpaces()
		if isUndefined(.jsonCompressSpaces)
			.jsonCompressSpaces = true
		end
		return .jsonCompressSpaces
	end
end