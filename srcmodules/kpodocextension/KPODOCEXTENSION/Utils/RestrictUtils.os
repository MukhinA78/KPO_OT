package KPODOCEXTENSION::Utils

public Object RestrictUtils inherits KPODOCEXTENSION::KpodocextensionRoot

	public function getRestrictedSettings( Object prgCtx )
	
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpodocex_restrict', 'RestrictSettings' )
		assoc ret = ( settings )?settings:Assoc.CreateAssoc()
		return ret
	end
end
