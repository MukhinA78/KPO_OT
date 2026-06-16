package PAWDATTRIBUTES::OverrideObjects

public Object AdvancedVersionType inherits PAWDATTRIBUTES::OverrideObjects::Patch
	
	private object AdvancedVersionType = LLIAPI::MetadataType::ColumnMetadataType::HasMajorMinorValue::AdvancedVersionType

	function Assoc GetDisplayValue(
		Object		prgCtx,
		Dynamic		value,
		Boolean		canSeeMinorVersions		= Undefined,
		Record		nodeRec					= Undefined )

		Assoc   rtnVal
		String  errMsg
		String  displayValue

		Boolean ok = TRUE
		Integer majorVersion = IsFeature( nodeRec, "WND_Version" ) ? nodeRec.WND_Version : Undefined


		if ( IsDefined( value ) && IsDefined( nodeRec ) )

			if ( IsFeature( nodeRec, "Major" ) && IsDefined( nodeRec.Major ) )

				if ( LLIAPI::NodeUtil.IsAdvancedVersionEnhanced( prgCtx ) )

					// advanced versioning (enhanced)

					if ( canSeeMinorVersions == TRUE )

						// use the value stored in the database which points to the last version (String)
						displayValue = value

					else

						if ( IsDefined( majorVersion ) )

							displayValue = Str.Format( "%1.0", majorVersion )

						end

					end

				else

					// advanced versioning (classic)

					if ( IsDefined( majorVersion ) )

						displayValue = Str.ValueToString( majorVersion )

					end

				end

			else

				// standard versioning
				displayValue = Str.ValueToString( nodeRec.versionnum )

			end
		//override start
		elseif ( IsDefined( value ) )
			displayValue = Str.String( value )
		//override end
		end

		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue

		return rtnVal
	end
	
	public function New()
		
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .AdvancedVersionType, 'GetDisplayValue', .GetDisplayValue )
		
		return _new
	end
end
