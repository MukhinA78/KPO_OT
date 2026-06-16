package KPOWFEXTENTION::PatchedObjects

public object #'eLink Agent'# inherits ELINK::#'eLink Agent'#

	override Script _ProcessMessages


		//
		//	Protected method
		//
		//	Takes a list of mail messages and determines how the message should be processed.
		//	The messages are processed in receiving order. First come, first serve.
		//
		//	Parameters:
		//
		//		session			eLink session information
		//		messages		The list of messages to process
		//
		//	Returns:
		//
		//		An assoc of messages that were processed successfully
		//
		function Assoc _ProcessMessages(
					Frame		session,
					Assoc		messages,
					Assoc		sortedByDate )

			Assoc		addresses
			Assoc		message
			Date		aDate
			Dynamic		address
			Dynamic		key
			Dynamic		messagePart
			Dynamic		result
			List		messageIDs
			String		errMsg

			Assoc		config = session.Config().config
			Boolean		deleteTempFiles = $eLink.ConfigUtil.GetKiniPref( 'debug.deleteTempFiles',
																				 	TRUE,
																				 	Elink::configUtil.PREF_SECTION,
																				 	session.fPrgCtx )
			Object		log = session.LogUtil()
			Object		util = .iMessageUtil


			// Sort by date.
			List		dates = List.Sort( Assoc.Keys( sortedByDate ) )

			// Process the messages based on receive date. First come, first serve.

			for aDate in dates

				// Get the messages that have the same Date.
				messageIDs = sortedByDate.( aDate )

				//
				// Keys are used for the loop instead of "for message in messages" because
				// a member of an assoc may need to be deleted and the only way to delete
				// from an assoc is by it's key
				//

				for key in messageIDs
					
					// Override begin
					boolean proceed = true
					// Override end
					
					// Get the message from file
					message = Str.StringToValue( Str.FileToString( messages.( key ) ) )

					//
					// Is this is just a plain message, not multipart?
					//
					
					if ( ( Assoc.IsKey( message, 'body' ) ) && ( IsDefined( message.body ) ) )

						// Read the bytes from the file
						message.body = ._GetBytesFromFile( message.body )

					else

						//
						// It's multipart, recurse through the message
						//

						for messagePart in message

							recurseMessage( messagePart, config )

						end

					end
					
					// Override begin
					Dynamic ss, headersss = $kpowfextention.ElinkMessagesSubsystem.GetItems()
					assoc subsystemsRes
					for ss in headersss
						if( ss && IsNotError(ss) && ss.fEnabled )
							subsystemsRes = ss.Execute( session.fPrgCtx, message )
							if( proceed )
								proceed = subsystemsRes.proceed
							end
						end 
					end
					if ( !proceed )
						continue
					end
					// Override end
					
					if ( IsDefined( message ) )

						// Does this message meets any restrictions?
						result = ._RestrictedMessage( message.header, config )

						// result.OK actually means "IsRestrictedMessage"

						if ( !result.ok )

							// Get all addresses that contain our virtual domain name
							addresses = util.GetAddresses( message.header, config )

							// For every address create a message

							for address in addresses

								._CreateMessage( session, messages, message, key, address.user )

							end

						else

							// Restricted message, don't add
							errMsg = Str.Format( [eLink_ErrMsg.DroppingMessage1From2TheMessageMatchedThe3RESTRICTIONParameter],
														 message.header.subject,
														 message.header.From,
														 result.errMsg )
							log.WarningMsg( errMsg )

						end

					else

						errMsg = Str.Format( [eLink_ErrMsg.CouldnTGetMessageFromFile1], messages.( key ) )
						log.WarningMsg( errMsg )

					end

					// May want to keep the temp file for debug reason.

					if ( deleteTempFiles )

						File.Delete( messages.( key ) )

					end

				end

			end

			return messages

		end

		function Void recurseMessage( Dynamic item, Dynamic config )

			Dynamic part


			if ( Type( item ) == ListType )

				//
				// It's a list type, message body will not in list but
				// maybe an assoc inside the list that could contain the
				// message body
				//

				for part in item

					recurseMessage( part, config )

				end

			elseif ( Type( item ) == Assoc.AssocType )

				//
				// Does this item contain our message body?
				//

				if ( ( Assoc.IsKey( item, 'body' ) ) && ( IsDefined( item.body ) ) )

					// Read the bytes from the file
					item.body = ._GetBytesFromFile( item.body )

				end

				//
				// This assoc may contain other assocs
				//		

				for part in item

					recurseMessage( part, config )

				end

			end

		end



	endscript

end
