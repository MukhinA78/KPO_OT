package PAWDPATCHES::OverrideObjects

public object ExtractionPkg inherits PAWDPATCHES::OverrideObjects::Patch
	private object ExtractionPkg = MULTIFILE::ExtractionPkg
	
	function String GetUniqueName( String directory, String fileName, Boolean msdos)
		
		String		name = fileName
		String		ext = ''
		Integer		unique = 1
		String		pathName
		Integer		pos
		Integer		tildePos
		Boolean		msdosShort = msdos 
		
		directory = directory[5 : length(directory)] 
		// Separate file name and extension
		// Check for MS DOS 8.3 Names.
		
		pos = Str.RChr( fileName, "." )
		if IsDefined( pos )
			name = fileName[:pos-1]
			ext = fileName[pos:]
		end
		
		// create the extraction path (directory and filename)
		// ext may be empty string
		
		pathName = Str.Format( "%1%2%3%4", directory, File.Separator(), name, ext )
		
		// keep looping until we have a unique filename
		
		while File.Exists( pathName )
			
			unique += 1
			
			tildePos = Length(Str.ValueToString( unique) ) + 1
			
			if (msdosShort)
				pathName = Str.Format( "%1%2%3%4%5%6", directory, File.Separator(), name[:(Length(name) - tildePos)], "~",unique, ext )	
			else
				pathName = Str.Format( "%1%2%3%4%5", directory, File.Separator(), name, unique, ext )
			end
		end
		
		return pathName
		
	end
	
	public function New()
		
		Dynamic _new = OS.NewTemp( this )
		.WrapNewScript( .ExtractionPkg, 'GetUniqueName', .GetUniqueName )
		
		return _new
	end
end
