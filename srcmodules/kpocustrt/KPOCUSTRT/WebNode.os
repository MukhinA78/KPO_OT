package KPOCUSTRT

public object WebNode inherits KPOCUSTRT::Root
	
	public		String	DocumentationHTML
	
	script #'0 SetDependencies'#
		
		//	This function is used by programmers in the builder to set .fDependencies
		//	(see .Documentation() for a description of .fDependencies).
		
		function void SetDependencies()
			
			// Done by produce() of kpocustrt
		
		end
		
	endscript

	script #'0 SetVersion'#
		
		// This script is used by programmers from the builder
		// to set the .fVersion feature.
		//
		Function void SetVersion()
		
			// Done by the produce() and UpdateVersionInfo() of customizatrionsrt.	
		end
		
	endscript
	
	public function Boolean DocDocumentFeature(Object obj, String feature)
		
		String	beginName
		
		if Str.Lower(feature) in {'0 setup', 'docdocumentfeature', 'documentation', 'documentationhtml', \
					'_subclasscreate' }
			return false
		end
		
		for beginName in {'fprototype'}
			if Str.Lower(feature[:Length(beginName)]) == beginname
				return false
			end
		end
		
		return true
	end

end
