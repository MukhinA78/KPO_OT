package KPOCUSTRT

public object Patch inherits KPOCUSTRT::Root

	public		String	fDisplay
	public		Boolean	fEnabled = FALSE

	script DisplayPatches
		
		// Display the patched objects and function in the debug window.
		
		function void Patch()
			String	objPath
			String	featureName
			Assoc	patches
			
			for featureName in OS.Features (this) 
				
				// ignore plain inherited (we only want new and overrides) 
				continueif OS.FeatureInfo (this, featureName)[6] == 2 
				
				if Type(this.(featureName)) in {ObjRefType, ObjectType}
					objPath = GetObjPath( this.(featureName).OSParent )
					patches.( objPath ) = GetObjFeatures( this.(featureName) )
				end
			end
			
			for objPath in Assoc.Keys( patches )
				for featureName in Assoc.Keys( patches.(objPath) )
					echo( objPath, '.', featureName, Str.Tab(), patches.(objPath).( featureName ))
				end
			end
		end
		
		function String GetObjPath( object theObject )
			
			String			path
			
			Boolean			continueFlag = TRUE
			Object			thisParent = theObject
			String 			ospaceName = OS.FileName( theObject )
			
			while( continueFlag )
				
				path = thisParent.OSName + '.' + path
				
				thisParent = OS.Parent( thisParent )
				continueFlag = ( OS.FileName( thisParent) == ospaceName )
			end
			
			return( Str.Upper( ospaceName ) + '.' + path[:-2] )
		end
		
		function Assoc GetObjFeatures ( \ 
			Object obj, \ 
			Object parent = OS.Parent( obj ), \ 
			String suffix = '_' + OS.fileName(obj), \ 
			List excludeScriptNames = { '__Init', 'fEnabled' } \
		) 
			
			String	featureName
			Assoc	rtnVal = Assoc.CreateAssoc()
			String	srcText
			
			for featureName in OS.Features (obj) 
				// ignores 
				continueif featureName in excludeScriptNames 
				
				// ignore plain inherited (we only want new and overrides) 
				continueif OS.FeatureInfo (obj, featureName)[6] == 2 
				
				// create feature if necessary 
				if not OS.IsFeature (parent, featureName) 
					rtnVal.(featureName) = 'Added' 
				
				else 
					// what to name the original 
					//String previousFeatureName = featureName + suffix 
					
					if Type( obj.(featureName) ) != ScriptType
						rtnVal.(featureName) = 'Patched' 
					else
						srcText = Compiler.Source(obj.(featureName))
						if Str.LocateI( srcText, featureName + suffix )
							rtnVal.(featureName) = 'Wrapped'
						else
							rtnVal.(featureName) = 'Patched'
						end
					end
					echo( featureName, Type( obj.(featureName) ))
				end 
				
			end 
			
			return rtnVal
		end
		
	endscript

	override script Documentation
		
		/*html
		
		<h2>How to patch Content Server functions with KPOCustRT.</h2>
		
		Sometimes Content Server doesn't behave like you hope it would.
		With OScript you are able to change the working of Content Server, but how to do it?
		Well, with KPOCustRT it is made easy and it will even work with the standard Content Server patches.
		What you have to do is the following:
		
		<ol>
		<li>Ask a more experienced developer if there is no other way to implement the functionality you need. 
		Writing a patch is really a last resort. 
		Content Server contains already a lot of hooks, so there is a big change that what you want is possible in another way.</li>
		<li>In stead of just replacing an existing function, think of a way to write a wrapper around it.
		This may require more work or even more thinking, but it will be paid back with an upgrade or when bugs are fixed in the function.
		</li>
		<li>Create an orphan from KPOCustRT Root\Patch in your own module.</li>
		<li>Set the feature fEnabled to true.</li>
		<li>Set the feature fDisplay to the name of your module.</li>
		<li>Run build OSpace.<br>
		Now the setup is complete and you can start to create your wrapper.</li>
		<li>Create an orphan of the object you want to patch in your module and call it 'Patched &lt;orphan&gt;'
		This way also other people know that this object will be patched by your module. Also make sure that the patched OSpace is locked by default. 
		</li>
		<li>In case your orphan has an __Init function, it needs to be disabled. 
		Either by setting fEnabled of your orphan to FALSE or by removing the code from the __Init function.</li>
		<li>Add your orphan to the globals and name it '&lt;orphan&gt;'. Move the feature from the globals object to the Patch orphan.</li>
		<li>Now you can write your wrapper scripts for existing functions or add functions to the object.
		The only thing you need to do is to change the function or feature. Just concentrate on that.<br>
		The patch function makes use of <a href="../UtilsRT/index.html">WrapScripts</a> for the patching.
		So see the documentation of that function for the detailed usage.</li>
		<li>In case your orphan's parent (wrap target) has over written the script that you want to wrap, and the script of parent's super class is
		also wrapped by your (this) module, you will need to create a variable String fSuffix in your wrapper object and give it a unique value. 
		Usually the value should be heading with your module's name and append with whatever unique to your wrapper.<br/>
		This is to avoid having duplicate name wrapped by the same module in different level.</li>
		</ol>
		<p>
		Whenever Content Server is restarted the wrapping will be done and it will be done after the patches are applied and all the OSpaces are initiated.
		During the start of Content Server, the patches will be logged in the thread file, so Open Text customer support is aware of any patches in case they need to solve issues.
		KPOCustRT makes use of this method itself for the implementation of HTMLmap functionality.
		Have a look at 'Patch WebScript' and 'Root\Patch\Standard' for the realization of the patch.
		The information displayed in the thread log is:
		</p>
		<pre>
		CustomizationRT Standard Patches
		    Patch WebScript
			WrapScripts of WEBLINGO.WebScript:
		        RunFileWithArglist
		</pre>
		
		<h3>Advanched usage</h3>
		<p>
		If you want to patch a module that may not be installed, then you can create your own patch function. 
		Orphan the Patch object from KPOCustRT and change its patch function. 
		In this case you are not able to orphan the object you need to patch from the OSpace, because it may not be installed.
		You need to detect the object at run time. In the example code below the forms module is patched if it is installed.
		<pre>
		// do the patches.
		
		Function void Patch()
			
			// patch form LLNode
			if IsDefined($FORMAPI)
				Object		llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeForm )
				if OS.IsTemp(llnode)
					llnode = llnode.OSParent
				end
				
				echo('    ', this.patchFormACL.OSName)
				$KPOCustRT.UtilsRT.WrapScripts(this.patchFormACL, llNode)
			end
		
			// patch form template LLNode
			if IsDefined($FORMAPI)
				Object		llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTemplate )
				if OS.IsTemp(llnode)
					llnode = llnode.OSParent
				end
				
				echo('    ', this.patchFormTemplateACL.OSName)
				$KPOCustRT.UtilsRT.WrapScripts(this.patchFormTemplateACL, llNode)
			end
		
		end 
		</pre>
		</p>
		<p>
		If you want to execute some code after all modules are initialized, you can just orphan the Patch object and implement the patch function the way you want.
		</p>
		
		*/
		
	endscript

	script ExportPatches
		
		// Export the patches and the originals to the file system for comparison.
		// The files are exported to $LLHOME\tmp\OSPACE\{orig|patch}\PatchedObject. 
		
		Function void ExportPatches(Boolean all = FALSE)
			//String		objPath
			String		featureName
			//Assoc		patches
			//Assoc		result
			String		destRootPath
			//String		destPath
			String		destOrigPath
			String		destPatchPath
			String		otHome = $Kernel.SystemPreferences.GetPrefGeneral( 'OTHOME' )
			String		suffix = '_' + OS.fileName(this)
			
			destRootPath = otHome + 'temp' + File.Separator() + Str.Upper( OS.FileName( this ) ) + File.Separator()
			//result = $Kernel.FileUtils.DeleteRecursive(destRootPath)
			$Kernel.FileUtils.DeleteRecursive(destRootPath)
			file.Create( destRootPath )
			file.Create( destRootPath  + 'orig' + File.Separator())
			file.Create( destRootPath  + 'patch' + File.Separator())
			
			for featureName in OS.Features (this) 
				
				// ignore plain inherited (we only want new and overrides) 
				continueif OS.FeatureInfo (this, featureName)[6] == 2 
				
				if Type(this.(featureName)) in {ObjRefType, ObjectType}
					destOrigPath = destRootPath + 'orig' + File.Separator() + this.(featureName).OSName + File.Separator()
					file.Create( destOrigPath )
					destPatchPath = destRootPath + 'patch' + File.Separator() + this.(featureName).OSName + File.Separator()
					file.Create( destPatchPath )
					
					exportObjPatches( this.(featureName), destOrigPath, destPatchPath, suffix, all )
					
				end
			end
		end
		
		function Assoc ExportObjPatches ( \ 
			Object	obj, \ 
			String	destOrigPath, \ 
			String	destPatchPath, \ 
			String	suffix, \
			Boolean	allFeatures = FALSE, \
			List	excludeScriptNames = { '__Init', 'fEnabled' } \
		)
			
			String	featureName
			Assoc	rtnVal = Assoc.CreateAssoc()
			String	srcText
			Integer	featureType
			
			for featureName in OS.Features (obj) 
				// ignores 
				continueif featureName in excludeScriptNames 
				
				// ignore plain inherited (we only want new and overrides) 
				continueif OS.FeatureInfo (obj, featureName)[6] == 2 
				
				featureType = Type(obj.(featureName))
				if allFeatures || featureType != ScriptType
					exportFeature( obj, featureName, destPatchPath, featureName )
					exportFeature( obj, featureName + suffix, destOrigPath, featureName )
				else
					srcText = Compiler.Source(obj.(featureName))
					if Str.LocateI( srcText, featureName + suffix )
						// nothing (wrapped)
					else
						// patched
						exportFeature( obj, featureName, destPatchPath, featureName )
						exportFeature( obj, featureName + suffix, destOrigPath, featureName )
					end
				end
			end 
			
			return rtnVal
		end 
		
		Function void exportFeature( Object obj, String featureName, String path, String fileName )
			File	outputFile
			if OS.IsFeature( obj, featureName )
				//Dynamic	featureType = Type(obj.(featureName))
				outputFile = File.Open(path + fileName + '.txt', File.WriteMode)
				if (/*os.IsValueSpecified( obj, featureName ) &&*/ Type(obj.(featureName)) == ScriptType )
					File.Write(outputFile, Compiler.Source(obj.(featureName)))
				else
					File.Write(outputFile, Str.String(obj.(featureName)))
				end
				File.Close(outputFile)
			end
		
		end
		
	endscript
	
	public function void Patch()
		
		String featureName
		Dynamic	sourceObject
		
		for featureName in OS.Features( this ) 
			
			// ignore plain inherited (we only want new and overrides) 
			continueif OS.FeatureInfo( this, featureName )[6] == 2 
			
			sourceObject = this.( featureName )
			
			if ( Type( this.( featureName ) ) in {ObjRefType, ObjectType} )
			
				if ( IsFeature( sourceObject, "fSuffix" ) && Length( sourceObject.fSuffix ) > 0 )
				
					echo( '    ', sourceObject.OSName, sourceObject.fSuffix )
					$KPOCustRT.UtilsRT.WrapScripts( sourceObject, OS.Parent( sourceObject ), sourceObject.fSuffix )
				else
					echo( '    ', sourceObject.OSName )
					$KPOCustRT.UtilsRT.WrapScripts( sourceObject )
				end
			end
		end
	end
	
	private function Boolean _Enabled()
		
		return .fEnabled
	end
	
	public function void __Init()
		
		//	Is this XMLExtension enabled?
		if ._Enabled()
			
			//	Register.
			$KPOCustRT.PatchSubsystem.RegisterItem( this, this )
		end
	end

end
