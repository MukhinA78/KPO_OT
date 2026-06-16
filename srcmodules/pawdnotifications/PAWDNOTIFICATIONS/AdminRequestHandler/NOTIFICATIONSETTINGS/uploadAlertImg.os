package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

public object uploadAlertImg inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		string		fname = r.file
		File		fr = File.Open( fname, File.ReadBinMode )
		Integer		size = 32000
		Integer		startidx = 0
		Bytes		totalBytes = Bytes.Allocate( fr.pSize )
		Bytes		readBytes  = Bytes.Allocate( size )
		
		for ( readBytes  = File.ReadBytes( fr, size );	\
			  readBytes != File.E_Eof;	\
			  readBytes  = File.ReadBytes( fr, size ) )
			
			Bytes.PutBytes( totalBytes,	\
							startidx,	\
							readBytes,	\
							Bytes.InPlace )
							
			startidx = startidx + Length( readBytes )
		end
		File.Close( fr )
		
		Dynamic		checkVal = InetMsgEncoding.EncodeBase64( totalBytes )
		String 		attached
		Assoc		ret
		if( checkVal.Status == 0 )
			attached = Bytes.GetString( checkVal.results, 0, Length( checkVal.results ) )
			ret = Assoc{'ok':true, 'data':attached, 'errMsg':'', 'key':r.rowKey, 'fileType':r.fileType}
		else
			ret = Assoc{'ok':false, 'data':'', 'errMsg':'Convertation data error.'}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
