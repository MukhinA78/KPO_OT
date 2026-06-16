package KPOWFEXTENTION::PatchedObjects::WEBWFP

public Object WFTaskUserInitiator inherits WEBWFP::WFTask::UserGroup::Initiator


	override function Assoc PutMapData(\
		Object		prgCtx,\
		Record		mapRec,\
		Record		taskInfo,\
		Record		r )

		Assoc               paneData
		Assoc               retVal
		Assoc               roleInfo
		Dynamic             user
		Integer             defaultDispo
		Integer             duration
		Integer             flags
		Integer             i
		Integer             performerID
		List                dispositions
		List                emptyDispos
		List                roleList
		Object              obj
		Real                time
		Record              p
		String              userName

		Integer             count = 0
		List                newPkgList = {}
		Object              uSession = prgCtx.USession()

		List                systemLanguages
		Assoc               dispsLocalized
		String              strSystemLanguage
		Integer             len
		Integer             smartViewTab = 3
		Boolean             displaySmartView = FALSE


		//
		// All we need to do here is massage the fields of
		// r into taskInfo... Sometimes we need to convert
		// a string to a date, but pretty simple really.
		//

		retVal.OK = TRUE

		if ( ( r.PaneIndex == 1 ) || ( r.PaneIndex == 0 ) )

			roleInfo = mapRec.MapInfo.ExAtts.LL_Role

			if ( IsDefined( roleInfo ) )

				obj = $WFMain.WFRoleSubsystem.GetItem( { roleInfo.Type, roleInfo.SubType } )

				if ( IsDefined( obj ) )

					roleList = obj.GetRoleNames( prgCtx, roleInfo.Data )

				end

			end

			//
			// Save the step name
			//

			if ( RecArray.IsColumn( r, 'Title' ) )

				taskInfo.Title = $LLIAPI.FormatPkg.ValToString( r.title )

			end

			//
			// Save the start date
			//

			if ( RecArray.IsColumn( r, 'StartDate' ) )

				taskInfo.StartDate = ._CrackDate( r.StartDate )

			end

			//
			// Save the priority
			//

			if ( RecArray.IsColumn( r, 'Priority' ) )

				taskInfo.Priority = Str.StringToInteger( r.Priority )

			end

			//
			// Save the instructions
			//

			if ( RecArray.IsColumn( r, 'Instructions' ) )

				taskInfo.Instructions = $LLIAPI.FormatPkg.ValToString( r.Instructions )

			end

			//
			// Save the recalc due dates flag
			//

			if ( RecArray.IsColumn( r, 'Recalc' ) )

				taskInfo.Flags |= WAPI.MAPTASK_FLAG_RECALCULATE

			else

				if ( ( taskInfo.Flags & WAPI.MAPTASK_FLAG_RECALCULATE ) == WAPI.MAPTASK_FLAG_RECALCULATE )

					taskInfo.Flags ^= WAPI.MAPTASK_FLAG_RECALCULATE

				end

			end

			//
			// Save the background send on flag
			//

			if ( RecArray.IsColumn( r, 'Bkgnsendon' ) )

				taskInfo.Flags |= WAPI.MAPTASK_FLAG_BKGNSENDON

			else

				if ( ( taskInfo.Flags & WAPI.MAPTASK_FLAG_BKGNSENDON ) == WAPI.MAPTASK_FLAG_BKGNSENDON )

					taskInfo.Flags ^= WAPI.MAPTASK_FLAG_BKGNSENDON

				end

			end

			//		
			// Save the email enablement setting
			//

			if ( RecArray.IsColumn( r, 'EnableEmail' ) )

				taskInfo.EXATTS.EnableEmail = TRUE
				taskInfo.Flags |= WAPI.MAPTASK_FLAG_EMAILENABLED

			else

				taskInfo.EXATTS.EnableEmail = FALSE

				if ( ( taskInfo.Flags & WAPI.MAPTASK_FLAG_EMAILENABLED ) == WAPI.MAPTASK_FLAG_EMAILENABLED )

					taskInfo.Flags ^= WAPI.MAPTASK_FLAG_EMAILENABLED

				end

			end

			//		
			// Save the single-view setting
			//

			if ( RecArray.IsColumn( r, 'DisplayView' ) && r.DisplayView && r.DisplayView == 'SingleView' )

				if ( ! ( IsFeature( taskInfo, "USERFLAGS" ) && Isdefined( taskInfo.USERFLAGS ) ) )

					taskInfo.USERFLAGS = Assoc.CreateAssoc()

				end

				if ( RecArray.IsColumn( r, 'pkgSelected_list' ) )

					// use r.pkgSelected_list first then r.pkgSelected

					newPkgList = r.pkgSelected_list

				elseif ( RecArray.IsColumn( r, 'pkgSelected' ) )

					newPkgList = { r.pkgSelected }

				end

				if ( Length( newPkgList ) == Length( taskInfo.USERFLAGS.PackageList ) )

					for i = 1 to Length( newPkgList )

						if ( newPkgList[ i ] != taskInfo.USERFLAGS.PackageList[ i ] )

							Assoc.Delete( taskInfo.USERFLAGS, "PackageListInherit" )

							break;

						end

					end

				else

					// Remove the map-level inheritance flag
					Assoc.Delete( taskInfo.USERFLAGS, "PackageListInherit" )

				end

				taskInfo.USERFLAGS.PackageList = newPkgList

			else

				if ( IsFeature( taskInfo, "USERFLAGS" ) && Isdefined( taskInfo.USERFLAGS ) )

					Assoc.Delete( taskInfo.USERFLAGS, "PackageList" )

					// Remove the map-level inheritance flag as well
					Assoc.Delete( taskInfo.USERFLAGS, "PackageListInherit" )

				end

			end

			//		
			// Save the smart view setting
			//

			if ( RecArray.IsColumn( r, 'DisplayView' ) && r.DisplayView && r.DisplayView == 'SmartView' )

				if ( ! ( IsFeature( taskInfo, "USERFLAGS" ) && Isdefined( taskInfo.USERFLAGS ) ) )

					taskInfo.USERFLAGS = Assoc.CreateAssoc()

				end

				taskInfo.USERFLAGS.SmartView = TRUE

				// reset the attribute settings: LPAD-53750

				if ( IsFeature( taskInfo.Form, "NONEDITABLE_ATTRIBS" ) )

					taskInfo.Form.NONEDITABLE_ATTRIBS = {}

				end

				if ( IsFeature( taskInfo.Form, "REQUIRED_ATTRIBS" ) )

					taskInfo.Form.REQUIRED_ATTRIBS = {}

				end

				if ( IsFeature( taskInfo.Form, "VISIBLE_ATTRIBS" ) )

					taskInfo.Form.VISIBLE_ATTRIBS = {}

				end

			else

				if ( IsFeature( taskInfo, "USERFLAGS" ) && Isdefined( taskInfo.USERFLAGS ) && IsFeature( taskInfo.USERFLAGS, "SmartView" ) && Isdefined( taskInfo.USERFLAGS ) )

					Assoc.Delete( taskInfo.USERFLAGS, "SmartView" )

				end

			end

			//		
			// Save the smart view attachments view setting
			//

			if ( RecArray.IsColumn( r, 'DisplayView' ) && r.DisplayView == 'SmartViewAttachmentsView' )

				if ( ! ( IsFeature( taskInfo, "USERFLAGS" ) && Isdefined( taskInfo.USERFLAGS ) ) )

					taskInfo.USERFLAGS = Assoc.CreateAssoc()

				end

				taskInfo.USERFLAGS.SmartViewAttachmentsView = TRUE

				// reset the attribute settings: LPAD-53750

				if ( IsFeature( taskInfo.Form, "NONEDITABLE_ATTRIBS" ) )

					taskInfo.Form.NONEDITABLE_ATTRIBS = {}

				end

				if ( IsFeature( taskInfo.Form, "REQUIRED_ATTRIBS" ) )

					taskInfo.Form.REQUIRED_ATTRIBS = {}

				end

				if ( IsFeature( taskInfo.Form, "VISIBLE_ATTRIBS" ) )

					taskInfo.Form.VISIBLE_ATTRIBS = {}

				end

			else

				if ( IsFeature( taskInfo, "USERFLAGS" ) && 
						Isdefined( taskInfo.USERFLAGS ) && 
						IsFeature( taskInfo.USERFLAGS, "SmartViewAttachmentsView" ) )

					Assoc.Delete( taskInfo.USERFLAGS, "SmartViewAttachmentsView" )

				end

			end

			//
			// Save the duration
			//

			if ( RecArray.IsColumn( r, 'Duration' ) )

				if IsDefined( r.Duration ) && Length( r.Duration )

					Boolean inDays = ( r.DurationUnits == "Days" )


					time = $LLIAPI.FormatPkg.StringToVal( r.Duration, RealType )

					if ( Type( time ) != RealType )

						retVal.OK = FALSE

						if inDays

							retVal.ErrMsg = [WebWork_ErrMsg.DurationMustBeANumberOfDays]

						else

							retVal.ErrMsg = [WebWork_ErrMsg.DurationMustBeANumberOfHours]

						end

					elseif ( time < 0 )

						retVal.OK = FALSE
						retVal.ErrMsg = [WebWFP_ErrMsg.DurationsMustBeNonNegative]

					else

						time = $LLIAPI.FormatPkg.ConvertToSeconds( inDays, time )

						if ( time <= 999993600 )

							duration = time
							taskInfo.DueDuration = duration

						else

							retVal.OK = FALSE
							retVal.ErrMsg = [WebWFP_ErrMsg.DurationTooLarge]

						end

					end

				else

					taskInfo.DueDuration = Undefined

				end

			end

			//
			// Save the group options
			//

			if RecArray.IsColumn( r, "GroupFlags" )

				taskInfo.EXATTS.GroupFlags = Str.StringToInteger( r.GROUPFLAGS )

			end

			//
			// Save the performer information
			//

			obj = $WebWork.WFTaskSubsystem.GetItem( { taskInfo.TYPE, taskInfo.SUBTYPE } )

			userName = Str.Trim( r.Performer_Name )

			if ( userName == '' )

				performerID = Undefined

			elseif ( userName == [WebWFP_HTMLLabel._Initiator_] )

				performerID = 0

			elseif ( userName[ 1 ] == '<' )

				performerID = -1

				if ( !( userName[ 2 : -2 ] in roleList ) )

					retVal.OK = FALSE
					retVal.ErrMsg = Str.Format( [WebWFP_ErrMsg.NotAKnownRole], userName )

				end

			else

				performerID = Str.StringToInteger( r.Performer_Id )

				if isDefined( performerId )

					user = UAPI.GetByID( uSession.fSession, performerID )

					if( IsError( user ) )

						retVal.OK = FALSE
						retVal.ErrMsg = [LLIAPI_ErrMsg.ErrorRetrievingUserRecord_]

					end

				else

					user = UAPI.GetUser( uSession.fSession, userName )

					if ( IsError( user ) )

						user = UAPI.Get( uSession.fSession, UAPI.GROUP, userName )

					end

					if ( !IsError( user ) )

						performerID = user[ 1 ].ID

					else

						retVal.OK = FALSE
						retVal.ErrMsg = Str.Format( [WebWFP_ErrMsg.IsNotAKnownUserOrGroup], userName )

					end

				end

			end

			if ( retVal.OK )

				retVal = obj.NewPerformer( prgCtx, taskInfo, performerID, userName )

			end

		elseif ( r.PaneIndex == 2 )

			//
			//Save the disposition types
			//Get all installed and enabled languages
			dispsLocalized = Assoc.CreateAssoc()
			systemLanguages = $Kernel.Locale.GetLocalesList()

			for i = 1 to 5

				if ( RecArray.IsColumn( r, Str.Format( "disposition_%1", i ) ) ) && \
						Length( r.( Str.Format( "disposition_%1", i ) ) )

					len = Length( dispositions )
					dispositions = List.SetAdd( dispositions, r.( Str.Format( "disposition_%1", i ) ) )
					//No dispositions with the same name are allowed
					//the SetAdd only adds a value when its not already in the list, so the length changes only when the name is unique

					if 	Length( dispositions ) > len

						//loop through all installed and enabled languages and create this format for the localized values
						//'DispositionsLocalized'=A<1,?,'Disp01'=A<1,?,'_de'='zu 1','_en'='to 1'>,'Disp02'=A<1,?,'_de'='zu 2','_en'='to 2'>>

						if ( IsNotError( systemLanguages ) )

							dispsLocalized.( r.( Str.Format( "disposition_%1", i ) ) ) = Assoc.CreateAssoc()

							for strSystemLanguage in systemLanguages

								if ( RecArray.IsColumn( r, Str.Format( "disposition_%1_%2", i, strSystemLanguage ) ) ) && \
										Length( r.( Str.Format( "disposition_%1_%2", i, strSystemLanguage ) ) )

									dispsLocalized.( r.( Str.Format( "disposition_%1", i ) ) ).( strSystemLanguage ) = r.( Str.Format( "disposition_%1_%2", i, strSystemLanguage ) )

								end

							end

						end

					else

						//set Error	
						retVal.OK = FALSE
						retVal.ErrMsg = [WebWork_ErrMsg.DispositionNotUnique]

					end

				else

					emptyDispos = { @emptyDispos, i }

				end

			end

			if RecArray.IsColumn( r, "disposition_selected" )

				defaultDispo = $LLIAPI.FormatPkg.StringToVal( r.disposition_selected, integerType )

				// Figure out the correct default number if some of the rows were left blank

				for i in emptyDispos

					if ( i < defaultDispo )

						count += 1

					end

				end

				defaultDispo -= count

				if ( Length( dispositions ) < defaultDispo )

					retVal.OK = FALSE
					retVal.ErrMsg = [WebWork_ErrMsg.DefaultDispositionMustHaveAName]

				end

			else

				defaultDispo = 1

			end

			if RecArray.IsColumn( r, "RequireDisposition" )

				flags |= $WFPDisposition

			end

			//
			// Save the permissions settings
			//

			if RecArray.IsColumn( r, "SeeAllComments" )

				flags |= $WFPComments

			end

			if RecArray.IsColumn( r, "SendForReview" )

				flags |= $WFPReview

			end

			if RecArray.IsColumn( r, "Delegate" )

				flags |= $WFPDelegate

			end

			if RecArray.IsColumn( r, "Signature" )

				flags |= $WFPSignature

			end

			if ( !Isdefined( taskInfo.USERFLAGS ) )

				taskInfo.USERFLAGS = Assoc.CreateAssoc()

			end

			taskInfo.USERFLAGS.Permissions = flags
			taskInfo.USERFLAGS.Dispositions = dispositions
			taskInfo.USERFLAGS.DispositionsLocalized = dispsLocalized
			taskInfo.USERFLAGS.DispositionDefault = defaultDispo


			if ( IsFeature( r, 'DispoChoice' ) )

				taskInfo.EXATTS.DispoChoice = r.DispoChoice

			else

				taskInfo.EXATTS.DispoChoice = Undefined

			end
			
			// TL MODIFICATIONS START			
			if  (IsFeature( r, 'CustomButtonText' ) && (IsFeature( r, 'CustomButtonAction' ) || IsFeature( r, 'CustomButtonFunc' )))
				
				integer index
				List CustomButtons = {}
				for index = 1 to Length(r.CustomButtonText_List)
					Assoc customButton
					customButton.Action = r.CustomButtonAction_List[index]
					customButton.Text = r.CustomButtonText_List[index]				
					customButton.Func = r.CustomButtonFunc_List[index]					
					CustomButtons = {@CustomButtons, customButton}
				end		
				taskInfo.USERFLAGS.CustomButtons = CustomButtons 
			end
			// TL MODIFICATIONS ENDS

		else

			//
			// Save the packages stuff	or the SmartViewtab Stuff
			//

			if ( IsFeature( taskInfo, "USERFLAGS" ) && ( IsFeature( taskInfo.USERFLAGS, "SmartView" ) || IsFeature( taskInfo.USERFLAGS, "SmartViewAttachmentsView" ) ) && ( r.PaneIndex == smartViewTab ) )

				//In this case the smartview tab is visible and the one posted back

				if RecArray.IsColumn( r, "AttributeForm" )

					if( IsUndefined( taskInfo.Form ) )

						taskInfo.Form = Assoc.CreateAssoc()

					end

					taskInfo.Form.AttributeForm = $WebLL.JSONUtils.ParseJSON( r.AttributeForm )

				end

			else

				//Dependent of the visibility of the smartview tab the i has to be set 

				if ( IsFeature( taskInfo, "USERFLAGS" ) && ( IsFeature( taskInfo.USERFLAGS, "SmartView" ) || IsFeature( taskInfo.USERFLAGS, "SmartViewAttachmentsView" ) ) )

					//in this case the smartviewtab is visible
					i = smartViewTab + 1
					displaySmartView = TRUE

				else

					//in this case the smartviewtab is not there
					i = smartViewTab
					displaySmartView = FALSE

				end

				for p in mapRec.WORK_PACKAGES

					obj = $WebWFP.WFPackageSubsystem.GetItem( { p.TYPE, p.SUBTYPE } )

					if ( IsDefined( obj ) && IsDefined( p.USERDATA ) )

						//for packages which are fIsSmartViewFormAble = true, when smartView is active, the tab is hidden
						//in this case the tab index values are shifted

						if ( ( displaySmartView == FALSE ) || !( obj.GetDataTypeObj().fIsSmartViewFormAble ) )

							paneData = obj.GetMapData( prgCtx, taskInfo, p.USERDATA )

							if ( IsDefined( paneData ) )

								if ( i == r.PaneIndex )

									retVal = obj.PutMapData( prgCtx, taskInfo, p.USERDATA, r )

									break

								else

									i += 1

								end

							end

						end

					end

				end

				// Save any callback data
				$WEBWFP.WFPkg.StoreCallbackData( taskInfo, r )

			end

		end

		return retVal

	end

end
