package SAPDMUTILS

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'sapdmutils'
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Assoc	checkVal
		checkVal.OK = TRUE
		
		.DoHelpInstall()
		
		if ( Str.CmpI( "yes", r.dofile ) == 0 )
			checkVal = .DoFileInstall()
		end
		
		if ( checkVal.OK )
			
			.DoDocumentationInstall()
			
			if ( .fHasDBSchema && Str.CmpI( "yes", r.dodb ) == 0 )
				checkVal = .DoDBInstall( r )
			end
					
			if ( checkVal.OK )
				
				checkVal = .DoCustomStep( r )
				
				if !( checkVal.OK )
					.fError = checkVal.ErrMsg
				end
			else
				.fError = Str.Format( "%1: %2", checkVal.ErrMsg, checkVal.APIError )
			end
		else
			.fError = checkVal.ErrMsg
		end
		
		if IsUndefined( .fError )
			
			$Kernel.SystemPreferences.AddPref( 'Modules', .Module().ModuleName(), .Module().VerNumAsString() )
			.fLocation = r.NextUrl
			
			if IsDefined( $JavaModule )
				$JavaModule.JavaModulePkg.GenerateStubDataXML()
			end
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'paramenters_ini_section', 'sapdmparams') 
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_current_unit', 'select uu.unit_id,department_id,unit_name   from SAPDM_USER_EXT uu inner join KUAF k on uu.user_id=k.id inner join sapdm_units u on u.system_id =uu.unit_id where UPPER(k.name)=UPPER(''%1'')') 
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_general_parameter', 'select s.value from sapdm_settings s inner join sapdm_parameters p on p.system_id = s.key where UPPER(p.paramtype) = UPPER(''Global'') and UPPER(paramname)=UPPER(''%1'')') 
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_unit_parameter', 'select s.value from sapdm_settings s inner join sapdm_parameters p on p.system_id = s.key where UPPER(p.paramtype) = UPPER(''Company'') and UPPER(paramname)=UPPER(''%1'') and s.company_id = %2') 
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_docsubtype_parameter', 'select s.value from sapdm_settings s inner join sapdm_parameters p on p.system_id = s.key where UPPER(p.paramtype) = UPPER(''Global'') and UPPER(paramname)=UPPER(''%1'')' ) 
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_xref_search', 'SELECT b.* FROM DTree a, RM_DocXRef b WHERE a.DataID=b.XDataID and b.XDataID = %1 and UPPER(b.DocXRefTyp) = UPPER(''%2'')')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'CategoriesVolDataID', '2004')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'loglevel','1')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'sql_unit_parent', 'select u.system_id unit_id,up.system_id parent_unit_id  from sapdm_departments d inner join sapdm_units u on d.system_id = u.department_id left outer join sapdm_units up on d.PARENTDEPARTMENT_ID = up.department_id  where u.system_id=%1')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'SapdmSysNumberGenerateSubtypes', '411,31350')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'GenerateSapdmSysNumberRequest', 'select sapdm_doc.get_new_doc_sysnumber as %1 from dual')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'complexquerymaxresults','5000')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'SapUser','SapServiceUser')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'ArchiveUser','ArchiveServiceUser')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'SapGroup','SapUsers')
		end
		return undefined
	end
end
