package KPOMARKETING::PatchedObjects::WFREST

public Object FORMWFAPI_FormDataTypes_Form inherits FORMWFAPI::FormDataTypes::Form

	override function Void __Init()

		if ( IsDefined( .fType ) && IsDefined( .fSubType ) )

			//TL to avoid double registration

			if ! $WFMain.WFPackageSubsystem.IsRegisteredItem( { .fType, .fSubType } )

				//	Register.

				$WFMain.WFPackageSubsystem.RegisterItem( this, { .fType, .fSubType } )


				$WFMain.WFPackageSubsystem.RegisterItem( this, 'WFDATATYPE_' + .OSName )

				if ( .fObjectFactory )

					$LLIAPI.ObjectFactorySubsystem.RegisterItem(
						this,
						{ $FactoryTypeWFDataType, { .fType, .fSubType } } )

				end

			end

		end

	end

end
