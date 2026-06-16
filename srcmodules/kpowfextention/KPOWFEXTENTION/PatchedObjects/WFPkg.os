package KPOWFEXTENTION::PatchedObjects

public Object WFPkg inherits WEBWFP::WFPkg


	override function Void StoreCallbackData(\
		Record		dataRec,\		// The mapInfo or task record
		Record		htmlData,\		// The record of data from the html page
		Boolean		saveNotSelected		= FALSE )
		/*
			 * PATCHED in kpowfextention
			 * + additional parameters field in step map
			 */
		Dynamic cbData
		Integer index
		List    cbInfo
		List    subdata
		String  field
		String  name
		String additionalParams //patched
		Integer cbID = $WFMain.WFConst.kCBRunEventScript
		List    callbacks = .GetCallbackFields()


		// Change the cbID if a WR Trigger event is being saved.

		if ( ( IsFeature( htmlData, 'cbID' ) ) && 
				( IsDefined( htmlData.cbID ) ) )

			cbID = Str.StringToInteger( htmlData.cbID )

		end

		for field in callbacks

			index = 1

			name = Str.Format( '%1_%2', field, index )

			if ( IsFeature( dataRec, field ) && IsFeature( htmlData, name ) )

				cbInfo = {}

				while ( IsFeature( htmlData, name ) )

					if ( IsDefined( htmlData.( name ) ) && Length( htmlData.( name ) ) )

						cbData = htmlData.( name )
						
						// patch kpowfextention start
						if ( IsDefined( htmlData.( name + "_" ) ) && Length( htmlData.( name + "_" ) ) )
							additionalParams = htmlData.( name + "_")
						else
							additionalParams = Undefined
						end
						// patch kpowfextention end

					else

						cbData = Undefined

					end

					index += 1

					name = Str.Format( '%1_%2', field, index )

					if ( IsDefined( cbData ) || saveNotSelected )

						cbInfo = { @cbInfo, { cbID, cbData, additionalParams } } //patch kpowfextention +additionalParams

					end

				end

				if ( Length( cbInfo ) == 0 )

					cbInfo = Undefined

				end

				// Extra processing for WR Trigger events.

				if ( ( IsDefined( dataRec.( field ) ) ) && 
						( Length( dataRec.( field ) ) > 0 ) && 
						( IsDefined( cbInfo ) ) )

					for subdata in dataRec.( field )

						if ( subdata[ 1 ] == cbID )

							dataRec.( field ) = List.SetRemove( dataRec.( field ), subdata )

						end

					end

					dataRec.( field ) = { @dataRec.( field ), @cbInfo }

				else


					dataRec.( field ) = cbInfo

				end

			end

		end

	end

end
