package KPOMARKETING::Functions

public Object FileUtils inherits KPOMARKETING::KPOMarketingRoot

	public function String GetMimeTypeByFileName( String filename )
		String fileExt = .GetFileExt( filename )
		String mimeType = 'application/octet-stream'
		mimeType = $WebDsp.MimeTypePkg.GetFileExtMIMEType(fileExt)
		return mimeType
	end
	
	public function String GetFileExt( String name )
		List nameparts = Str.elements( name, '.')
		
		if( length( nameparts ) > 0 )
			return nameparts[ length( nameparts ) ]
		end
		
		return ''
	end
	
	public function String GetFileNameWithoutExt( String name )
		
		List nameparts = Str.elements( name, '.')
		
		if( length( nameparts ) > 0 )
			return nameparts[ 1 ]
		end
		
		return ''
	end
	
	function String PutDataInFile( Dynamic data, \
								   String tempPath, \
								   Boolean isBin )
		
		File f
		String fileSpec, fileName
		
		if ( isBin )
			fileName = "bin"
		else
			fileName = "msg"
		end
		
		fileSpec = Str.Format(	"%1%2-%3-%4.%5", \
							 	tempPath, \
								System.ThreadID(),\
								Date.Tick(), \	
								Date.DateInteger( Date.Now() ), \
								fileName )
			
		if ( isBin )
			f = File.Open( fileSpec, File.WriteBinMode )
		else
			f = File.Open( fileSpec, File.WriteMode )
		end
		
		if ( IsNotError( f ) )
			if ( isBin )
				File.WriteBytes( f, data )
			else
				File.Write( f, data )
			end		
			File.Close( f )
		end
		
		return fileSpec
	end
end
