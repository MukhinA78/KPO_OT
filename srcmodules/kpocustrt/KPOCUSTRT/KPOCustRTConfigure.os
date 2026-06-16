package KPOCUSTRT

public object KPOCustRTConfigure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'KPOCustRT'


	override script DoFileInstall
	
			
				//Performs the module's file install.
				
				function Assoc DoFileInstall()
				
					Assoc		retVal
					List		thisCopy
						
					Object		myModule = .Module()
						
				
					retVal.OK = TRUE
				
					// We don't want webbuilder.lxe to be removed, so it can not be in the fFilesToCopy feature,
					// but we still need to copy it, so we copy it explicitly.
					for thisCopy in { @myModule.fFilesToCopy, {'%3lxe%1','%2..%1'} }
				
						String		fromPath = FileNameBuilder( thisCopy[ 1 ], myModule )
						String		toPath = FileNameBuilder( thisCopy[ 2 ], myModule )
						retVal = $Kernel.FileUtils.CopyOverlay( fromPath, toPath )
						
						
						if ( !retVal.OK )
							
							// Scream about it, but don't report error to request handler.
							// We don't want to stop the other parts of install as 
							// the policy is "If it has already been done, it is safe
							// to do it again."
							
							echo( "Copy of support files failed. Perhaps they have already been installed?" )
							echo( "Error returned by CopyOverlay() was: ", retVal.ErrMsg )
							
							retval.OK = TRUE
							break
						end
						
					end
					
					return retVal
				
				end
				
				
				// The various %'s mean the following:
				//		
				//			%1		File.Separator()
				//			%2		$Kernel.ModuleUtils.FindModulePath()
				//			%3		$Kernel.ModuleUtils.FindModulePath( 'yourModuleNameHere' )
				//			%4		WebSupport Folder
				//			%5		this module's name
				//
				// and m represents the module
				//
				Function String FileNameBuilder( String s, Object m )
				
					Object		mUtils = $Kernel.ModuleUtils
					String		retVal
					
					retVal = Str.Format( s, \
											File.Separator(), \
											mUtils.FindModulePath(), \
											mUtils.FindModulePath( m.ModuleName() ), \
											$WebDsp.WebModuleUtils.SupportPath(), \
											m.ModuleName() )
				
					return retVal
					
				end
			
		
	
	endscript

end
