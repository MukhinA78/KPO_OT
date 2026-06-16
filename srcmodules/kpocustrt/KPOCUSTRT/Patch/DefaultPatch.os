package KPOCUSTRT::Patch

public object DefaultPatch inherits KPOCUSTRT::Patch
	script Comments
	
			
				
				#ifdef COMMENTS
				
				Made by Hans Stoop
				
				Comments on the changes in the pat file.
				
				#endif
			
		
	
	endscript

	
	public function Object Init()
			
			Object	obj = Os.NewTemp( this )
			
			return obj
		end

	script createPatch
	
			
				$PatchUtils.Dump( 'pat2004.....' )
			
		
	
	endscript
end
