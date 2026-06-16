package KPODICTIONARIES::AdminRequestHandler::DB

public object dbSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'settings\dbSettings.html'
	public		Dynamic	fDBData
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request)
		
		Object		prgCtx	= $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPODICTIONARIES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_Dictionaries_GlobalMethodsDef"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_Dictionaries_GlobalMethodsDef.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_Dictionaries_GlobalMethodsDef.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_Dictionaries_GlobalMethodsParams"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_Dictionaries_GlobalMethodsParams.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_Dictionaries_GlobalMethodsParams.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_DictionariesList"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_DictionariesList.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_DictionariesList.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_DictionariesAttrs"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_DictionariesAttrs.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_DictionariesAttrs.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_AttrNames"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_AttrNames.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_AttrNames.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_DictNames"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_DictNames.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_DictNames.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocs_CreatedCompaundDocs"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocs_CreatedCompaundDocs.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocs_CreatedCompaundDocs.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocDictList"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocDictList.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocDictList.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocMValues"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocMValues.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocMValues.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocMValuesVersionFlags"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocMValuesVersionFlags.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocMValuesVersionFlags.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocMValuesHistoryData"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocMValuesHistoryData.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocMValuesHistoryData.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_DictsRecordsRights"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_DictsRecordsRights.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_DictsRecordsRights.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_MDicts_Values"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_MDicts_Values.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_MDicts_Values.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_MDicts_HistValues"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_MDicts_HistValues.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_MDicts_HistValues.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_MDicts_DisplayValues"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_MDicts_DisplayValues.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_MDicts_DisplayValues.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_DictsFilters"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_DictsFilters.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_DictsFilters.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_MainDictsForFilters"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_MainDictsForFilters.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_MainDictsForFilters.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "PMEDocMValuesSequence"
		confAssoc.data.(i).DBObjectType = "sequence"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_PMEDocMValuesSequence.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_PMEDocMValuesSequence.sql"
		i+=1
		confAssoc.data.(i) = Assoc.CreateAssoc()
		confAssoc.data.(i).DBObjectName = "KPO_DictsPerm"
		confAssoc.data.(i).DBObjectType = "table"
		confAssoc.data.(i).order = i
		confAssoc.data.(i).isExists = $SSCOMMON.Utils.getInstallObjectStatus(prgCtx, confAssoc.data.(i))
		confAssoc.data.(i).isAbsent = !confAssoc.data.(i).isExists
		confAssoc.data.(i).InstallScriptName = "Install_KPO_DictsPerm.sql"
		confAssoc.data.(i).DeleteScriptName = "Delete_KPO_DictsPerm.sql"
		.fDBData = confAssoc
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODICTIONARIES.DictionarySettingsDescr])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({ guiComponents.livelink })
		pageManager.SetTitleString([KPODICTIONARIES.DictionarySettingsDescr])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
