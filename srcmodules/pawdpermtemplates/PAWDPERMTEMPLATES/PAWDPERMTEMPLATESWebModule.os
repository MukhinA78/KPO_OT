package PAWDPERMTEMPLATES

public object PAWDPERMTEMPLATESWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pawdpermtemplates'
	override	String	fName = 'PAWDPERMTEMPLATES'
	override	List	fOSpaces = { 'pawdpermtemplates' }
	override	String	fSetUpQueryString = 'func=pawdpermtemplates.configure&module=pawdpermtemplates&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fFilesToCopy = { { '%3support%1', '%4%5%1' },
										  { '%3help%1', '%4help%1' },
										  { '%3adminhelp%1', '%4adminhelp%1' },
										  { '%3documentation%1', '%6%5%1' } }
	override	List	fDependencies = { { 'kernel', 16, 2 }, {'sscommon', 21, 4} }
	override	List 	fHelpMappings = {}

	override	List	fAdminHelpMappings = {
						{'pawdpermtemplates.exclusionusers', 'pawdpermtemplates-exclusionusers.html'},
						{'pawdpermtemplates.ExclusionUsersSetup', 'pawdpermtemplates-ExclusionUsersSetup.html'}
						}

	override script #'0 DumpModuleConfigToFile'#

		// 0 DumpModuleConfigToFile -- to be run in the builder any time
		//		you have changed values of the features in your module object.
		//		This method causes a file named {moduleName}.ini to be created 
		//		which contains all the information needed before the module's 
		//		ospace is opened.
		//
		// This function uses fileprefs to make a 'module configuration file'.
		// This file can be inspected to determine dependencies and such before 
		// installation of the module

		function DumpModuleConfigToFile( String outFileName = $Kernel.ModuleUtils.ModuleIniPath( .ModuleName() ) )

			FilePrefs		fprefs
			Integer			i	
			List			d	
			List			key	
			String			ospace


			//
			// Get rid of the old module config file
			//
			File.Delete( outFileName )

			//
			// Create the new one...
			//

			if ( Fileprefs.Create( outFileName ) == FILEPREFS.OK )

				fprefs = Fileprefs.Open( outFileName )

				if ( IsDefined( fprefs ) && !IsError( fprefs ) )

					//
					// Now for every dependency, mention it to the prefs file
					//
					i = 0

					for d in .Dependencies()

						i = i + 1

						if ( Fileprefs.AddPref(
							 	fprefs,
							 	"dependencies",
							 	Str.Format( "requires_%1", i ),
							 	Str.ValueToString( d ) ) != 
							 FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					//
					// Description
					//

					if ( FilePrefs.AddPref( fprefs, "description", "moduleName", .ModuleName() ) != FILEPREFS.OK )

						echo( "Bad add of pref" )

					end

					if ( FilePrefs.AddPref( fprefs, "description", "Name", .Name() ) != FILEPREFS.OK )

						echo( "Bad add of pref" )

					end

					if ( FilePrefs.AddPref( fprefs, "description", "Version", .Version() ) != FILEPREFS.OK )

						echo( "Bad add of pref" )

					end

					//
					// Install stuffs
					//

					if ( FilePrefs.AddPref( fprefs, "install", "Url", .fSetUpQueryString ) != FILEPREFS.OK )

						echo( "Bad add of pref" )

					end

					i = 0

					for ospace in .fOSpaces

						i = i + 1

						if ( Fileprefs.AddPref( fprefs, "OSpaces", Str.Format( "ospace_%1", i ), ospace ) !=
							   FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					i = 0

					for ospace in .fAPIOSpaces

						i = i + 1

						if ( Fileprefs.AddPref( fprefs, "APIOSpaces", Str.Format( "ospace_%1", i ), ospace ) !=
							   FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					for i = Length( .fHelpMappings ) downto 1

						key = .fHelpMappings[ i ]

						if ( Fileprefs.AddPref(
							 	fprefs,
							 	"HelpMap",
							 	Str.Format( "mapping_%1", i ),
							 	Str.ValueToString( key ) ) != 
							 FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					for i = Length( .fAdminHelpMappings ) downto 1

						key = .fAdminHelpMappings[ i ]

						if ( Fileprefs.AddPref(
							 	fprefs,
							 	"AdminHelpMap",
							 	Str.Format( "mapping_%1", i ),
							 	Str.ValueToString( key ) ) != 
							 FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					if ( .f64BitIntegerSupport )

						if ( FilePrefs.AddPref(
							 	fprefs,
							 	"description",
							 	"Is64BitIntegerSupport",
							 	.Is64BitIntegerSupportedLabel() ) != 
							 FILEPREFS.OK )

							echo( "Bad add of pref" )

						end

					end

					DumpPrefs( fprefs )

					Fileprefs.Close( fprefs )

				else

					echo( Str.Format( "Error opening prefs file: '%1'", outFileName ) )

				end

			else

				echo( Str.Format( "Error creating prefs file: '%1'", outFileName ) )

			end

		end


		function void Dumpprefs( FILEPREFS fprefs )

			Assoc		sectionValues
			List		sections
			List		valueKeys
			String		key	
			String		section


			sections = Fileprefs.ListSections( fprefs )

			if ( IsDefined( sections ) )

				for section in sections

					echo( section )

					sectionValues = Fileprefs.ListValues( fprefs, section )

					if ( IsDefined( sectionValues ) )

						valueKeys = Assoc.Keys( sectionValues )

						for key in valueKeys

							echo( '   ', key, '=', sectionValues.( key ) )

						end

					else

						echo( "Could not retrieve section values for ", section )

					end

				end

			end

		end


	endscript

	

end

