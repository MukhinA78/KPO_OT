package KPOCUSTRT

public object #'Patch WebScript'# inherits WEBLINGO::WebScript
	
	override function Dynamic RunFileWithArglist( \
		Dynamic		srcfile, \
		Dynamic		outfile,\
		Dynamic		dataThis = undefined,	\
		List		args = {}, \
		Boolean		mainScript = FALSE, \
		Boolean		withinScript = FALSE )
		
		Dynamic		newFile 
		Dynamic		actualSrcFile
		
		if IsDefined( srcFile )
			newFile = $KPOCustRT.HTMLMaps.( srcfile )
		end
		
		if IsDefined( newFile )
			actualSrcFile = newFile
		else
			actualSrcFile = srcFile
		end
		
		return .RunFileWithArgList_KPOCustRT( \
			actualSrcFile, \
			outFile, \
			dataThis, \
			args, \
			mainScript, \
			withinScript )
	end

end
