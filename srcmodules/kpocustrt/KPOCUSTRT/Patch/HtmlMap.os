package KPOCUSTRT::Patch

/**
 * 
 * HtmlMap makes it possible to replace standard Content Server webLingo files with webLingo files stored in a different directory.
 * This will typically be a module directory. Content Server need to be restarted to reflect new mappings.
 * With HtmlMap you don't need to change standard Content Server webLingo files. 
 * It is also easy to return to the original files, by just disabling the mapping or rename the files. Open Text support will be grateful to you.
 * 
 * Usage:
 * 1. Orphan this object in your OSpace.
 * 2. Set fEnabled to TRUE.
 * 3. Run BuildOSPace
 * 4. When changing a file in LLHOME\html
 * 	- copy the file to moduledir\modulemap
 * 	- make you changes to the local copy
 * 5, When changing a file in a module, for example webnode_2_2_0\html\browse.html
 * 	- copy the file to moduledir\modulemap\<modulename> (moduledir\modulemap\webnode) or 
 * 		moduledir\htmlmap\module\<moduledirname>\html (moduledir\htmlmap\module\webnode_2_2_0\html)
 * 	- make you changes to the local copy
 * 6. Restart Content Server so the mapping will be made.
 * 
 * See the specific mapping functions for more detailed explanantion of their working.
 *  
 */
public object HtmlMap inherits KPOCUSTRT::Patch

	override	String	fDisplay = 'HTMLMap'


	
	public function boolean AddMap( \
			String	fromTemplate, \
			String	toTemplate )
			
		
			Dynamic retVal
			Dynamic maps = $KPOCustRT.HTMLMaps
			
			if IsUndefined( fromTemplate )
				return false
			end
		
			echo(Str.Format("%3%3htmlmap: Mapping file %1 to %2", fromTemplate, toTemplate, Str.Tab()))
		
			if Assoc.IsKey( maps, fromTemplate )
			
				Echo( "WARNING: Duplicate Template Mapping skipped: ", fromTemplate)
				Echo( "WARNING: Already mapped to: ", maps.( fromTemplate ))
				retVal = false
				
			elseif IsUndefined( fromTemplate )
				Echo( "WARNING: Undefined Template Mapping skipped")
				retVal = false
			else
				maps.( fromTemplate ) = toTemplate
				retVal = true
			end
			
			return retVal	
			
		end


	/*
		Map complete directory structure
		Typical usage will be to put the following startup code in your ospace root
		
		String filePath = $<module>.<module>WebModule.pathPrefix()
		String installDir = $HTMLFilePrefix[:-6]
		
		$KPOCustRT.HtmlMap.MapDirectory(installDir, filePath + 'HTMLmap')
		
		In your own module you create a directory 'HTMLmap', which has the same directory structure as
		the standard Content Server installation directory. 
		
		If you want to replace the webLingo file 'browse.html' in the module webnode, 
		you need to put the adapted 'browse.html' file in the directory HTMLmap\webnode_8_1_2\html.
		If you want to replace the standard webLingo file 'commonheader.html', 
		you need to put the adapted 'commonheader.html' file in the directory HTMLmap\html.
		
		*/
	public function MapDirectory(String fromDir, String toDir)
		
			String name
			
			echo(Str.Format("%3htmlmap: Mapping directory %1 to %2", fromDir, toDir, Str.Tab()))
			for name in File.FileList(toDir)
				if File.IsDir(name)
					MapDirectory(fromDir + File.GetName(name), name)
				else
					.AddMap(fromDir + File.GetName(name),name)
				end
			end
		
		end

	
	public function void MapLLVersion( Object root )
			Object module = $Kernel.ModuleSubsystem.GetRefItem( root )
			List	llVersion
			String	version
			String	pathHTML
			String	path
			String	name
			
			echo('MapLLVersion: ', module.fName)
			if IsDefined(module) && IsNotError(module)
				llVersion = System.AppVersionList()
				llVersion ={@llVersion[1:2], @llVersion[4:], System.AppPatchLevel()}
				
				pathHTML = module.HTMLPrefix()
				path = module.HTMLPrefix()
				
				for version in llVersion
					path += version + File.Separator()
					for name in File.FileList(path)
						if File.IsDir(name)
							// nothing
						else
							.AddMap(pathHTML + File.GetName(name), name)
						end
					end
				end
				
				
			
			end
		
		
		end

	/*
		Map complete directory structure
		Typical usage will be to put the following startup code in your ospace root
		
		String filePath = $<module>.<module>WebModule.pathPrefix()
		
		$KPOCustRT.HtmlMap.MapModules(filePath + 'moduleMap')
		
		In your own module you create a directory 'moduleMap', which has a subdirectory for each module
		you want to map. The global webLingo files are not put in a subdirectory.
		If you want to replace the webLingo file 'browse.html' in the module webnode, 
		you need to put the adapted 'browse.html' file in the directory moduleMap\webnode.
		If you want to replace the standard webLingo file 'commonheader.html', 
		you need to put the adapted 'commonheader.html' file in the directory moduleMap.
		*/
	public function MapModules(String toDir, String fromModule = UNDEFINED)
		
			String name
			echo(Str.Format("%2htmlmap: Mapping modules to %1", toDir, Str.Tab))
			for name in File.FileList(toDir)
				if File.IsDir(name)
					MapModules(name, File.GetName(name)[:-2])
				else
					if IsUndefined(fromModule)
						.AddMap($HTMLFilePrefix + File.GetName(name),name)
					else
						.AddMap(.ModuleTemplate( fromModule, File.GetName(name)), name)
					end
				end
			end
		
		end

	
	public function Object Module( String modName = Undefined )
			
			Object		retVal
		
		
			if ( IsUndefined( modName ) )
			
				retVal = $Kernel.ModuleSubsystem.GetRefItem( this )
			
			else
			
				retVal = $Kernel.ModuleSubsystem.GetItem( modName )
			
			end
		
			return retVal
		end

	
	public function Dynamic ModuleTemplate( \
			String moduleName, \
			String templateName )
			
			Dynamic	retVal = undefined
			
			Object	module = .Module( moduleName )
			
			if IsDefined( module )
				Dynamic	htmlPrefix = module.HTMLPrefix()
				
				if IsDefined( htmlPrefix )
					retVal = htmlPrefix + templateName
				end
			else
				echo (Str.Format( "Unable to get module %1. Probably it is not initialized yet. Orphan '%1 Root' into your own module tot correct the initialization order.", moduleName ) )
			end
			
			return retVal
		end

	override script Patch
	
			
				// Specify the mappings
				
				Function void HTMLMap()
					Object	module = $Kernel.ModuleSubsystem.GetRefItem( this )
					String filePath = module.pathPrefix()
					String installDir = $HTMLFilePrefix[:-6]
					
					echo( Str.Format( '%1HTML mapping by module "%2" (%3)', Str.Tab(), module.fName, module.fModuleName ))
				
					// Inplement your own mapping
					
					// map webLingo file in the modulemap directory based on the module name.
					// maps modulemap\base.html onto LLHOME\html\base.html
					// maps modulemap\webnode\browse.html onto LLHOME\module\webnode_2_2_0\html\browse.html
					.MapModules(filePath + 'modulemap')
				
					// map webLingo file in the modulemap directory based on the module name and version.
					// maps htmlmap\html\base.html onto LLHOME\html\base.html
					// maps htmlmap\module\webnode_2_2_0\html\browse.html onto LLHOME\module\webnode_2_2_0\html\browse.html
					.MapDirectory(installDir, filePath + 'htmlmap')
				
				end 
			
		
	
	endscript

	
	public function boolean RemoveMap( String	fromTemplate )	
		
			Dynamic retVal
			Dynamic maps = $KPOCustRT.HTMLMaps
			
			if !Assoc.IsKey( maps, fromTemplate )
			
				Echo( "WARNING: Template not mapped: ", fromTemplate)
				retVal = false
				
			else
			
				Assoc.Delete( maps, fromTemplate )
				retVal = true
			
			end
			
			return retVal	
			
		end

end
