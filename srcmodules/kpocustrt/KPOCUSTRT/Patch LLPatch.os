package KPOCUSTRT

public object #'Patch LLPatch'# inherits LLPATCH::Utils
	
	override function String Patch( \
		String		directory = undefined, \	// all patches in this directory
		Integer		minPatchLevel = 0 )			// only patches ABOVE this level
		
		Object patch
		
		String retString = .Patch_KPOCustRT(directory, minPatchlevel)
		
		for patch in $KPOCustRT.PatchSubsystem.GetItems()
			echo(patch.fDisplay)
			patch.Patch()
		end
		
		return retString 
	end
	
	public function void __Init()
		echo("Wrapping LLPatch.Utils scripts")
		$KPOCustRT.UtilsRT.WrapScripts(this)
	end

end
