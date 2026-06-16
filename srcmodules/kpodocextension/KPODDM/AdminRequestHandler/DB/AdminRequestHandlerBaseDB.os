package KPODDM::AdminRequestHandler::DB

public Object AdminRequestHandlerBaseDB inherits KPODDM::AdminRequestHandler::AdminRequestHandler
	override Boolean fEnabled = false
	
	public String schemaName = "dbo" // For testing on DEV landscape: "mock", "mock_kpoddm_clean"

	public function Assoc GetServiceScriptRegistry()
		Assoc scripts = Assoc.CreateAssoc()
		scripts.seedData = "data/Seed_KPO_DDM_Data.sql"
		scripts.runMigrations = "migrations/Migrate_KPO_DDM.sql"
		return scripts
	end
	
	public function Assoc GetDBObjectRegistry(String schemaName)
		Assoc objects = Assoc.CreateAssoc()
		Integer i = 1
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_Matrix",
			"objects/tables/Install_KPO_DDM_Matrix.sql",
			"objects/tables/Delete_KPO_DDM_Matrix.sql",
			"Main DDM matrix table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_Documents",
			"objects/tables/Install_KPO_DDM_Documents.sql",
			"objects/tables/Delete_KPO_DDM_Documents.sql",
			"DDM documents table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_DocumentDisciplines",
			"objects/tables/Install_KPO_DDM_DocumentDisciplines.sql",
			"objects/tables/Delete_KPO_DDM_DocumentDisciplines.sql",
			"DDM document disciplines table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_MatrixStatuses",
			"objects/tables/Install_KPO_DDM_MatrixStatuses.sql",
			"objects/tables/Delete_KPO_DDM_MatrixStatuses.sql",
			"DDM matrix statuses dictionary")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_DocumentStatuses",
			"objects/tables/Install_KPO_DDM_DocumentStatuses.sql",
			"objects/tables/Delete_KPO_DDM_DocumentStatuses.sql",
			"DDM document statuses dictionary")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_Roles",
			"objects/tables/Install_KPO_DDM_Roles.sql",
			"objects/tables/Delete_KPO_DDM_Roles.sql",
			"DDM roles dictionary")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_DisciplineProjects",
			"objects/tables/Install_KPO_DDM_DisciplineProjects.sql",
			"objects/tables/Delete_KPO_DDM_DisciplineProjects.sql",
			"DDM discipline projects table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_DisciplineProjectUsers",
			"objects/tables/Install_KPO_DDM_DisciplineProjectUsers.sql",
			"objects/tables/Delete_KPO_DDM_DisciplineProjectUsers.sql",
			"DDM discipline project users table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_WFData",
			"objects/tables/Install_KPO_DDM_WFData.sql",
			"objects/tables/Delete_KPO_DDM_WFData.sql",
			"DDM workflow data table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_AUDIT",
			"objects/tables/Install_KPO_DDM_AUDIT.sql",
			"objects/tables/Delete_KPO_DDM_AUDIT.sql",
			"DDM audit table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_WF_RoleTaskAssignments",
			"objects/tables/Install_KPO_DDM_WF_RoleTaskAssignments.sql",
			"objects/tables/Delete_KPO_DDM_WF_RoleTaskAssignments.sql",
			"DDM role task assignments table")
		
		i = .AddRegistryObject(objects, i, "table", schemaName, "KPO_DDM_WF_RoleTaskAssignmentHistory",
			"objects/tables/Install_KPO_DDM_WF_RoleTaskAssignmentHistory.sql",
			"objects/tables/Delete_KPO_DDM_WF_RoleTaskAssignmentHistory.sql",
			"DDM role task assignment history table")
		
		
		i = .AddRegistryObject(objects, i, "view", schemaName, "KPO_DDM_WF_Tasks",
			"objects/views/Install_KPO_DDM_WF_Tasks.sql",
			"objects/views/Delete_KPO_DDM_WF_Tasks.sql",
			"DDM workflow tasks view")
	
		return objects
	end
	
	// TODO: заменить возвращемый тип с Boolean на Assoc
	public function Boolean GetDBObjectStatus(Object prgCtx, String schemaName, String objectType, String objectName, String parentObjectName = undefined)
		String sqlCheck
		if objectType == "table"
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.tables t " +
				"join sys.schemas s on s.schema_id = t.schema_id " +
				"where s.name = N'%1' and t.name = N'%2' " +
				") then 1 else 0 end as res",
				schemaName, objectName)
		elseif objectType == "view"
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.views v " +
				"join sys.schemas s on s.schema_id = v.schema_id " +
				"where s.name = N'%1' and v.name = N'%2' " +
				") then 1 else 0 end as res",
				schemaName, objectName)
		elseif objectType == "sequence"
	
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.sequences sq " +
				"join sys.schemas s on s.schema_id = sq.schema_id " +
				"where s.name = N'%1' and sq.name = N'%2' " +
				") then 1 else 0 end as res",
				schemaName, objectName)
	
		elseif objectType == "index"
			if IsUndefined(parentObjectName) || parentObjectName == ""
				return false
			end
	
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.indexes i " +
				"join sys.tables t on t.object_id = i.object_id " +
				"join sys.schemas s on s.schema_id = t.schema_id " +
				"where s.name = N'%1' and t.name = N'%2' and i.name = N'%3' " +
				") then 1 else 0 end as res",
				schemaName, parentObjectName, objectName)
		elseif objectType == "sp"
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.procedures p " +
				"join sys.schemas s on s.schema_id = p.schema_id " +
				"where s.name = N'%1' and p.name = N'%2' " +
				") then 1 else 0 end as res",
				schemaName, objectName)
		elseif objectType == "function"
			sqlCheck = Str.Format(
				"select case when exists ( " +
				"select 1 " +
				"from sys.objects o " +
				"join sys.schemas s on s.schema_id = o.schema_id " +
				"where s.name = N'%1' and o.name = N'%2' " +
				"and o.type in (N'FN', N'IF', N'TF', N'FS', N'FT') " +
				") then 1 else 0 end as res",
				schemaName, objectName)
		else
			return false
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, sqlCheck)
		if !res.ok || $KPODDM.isEmpty(res, "value")
			return false
		end
		
		return res.value[1].res == 1
	end
	
	private function Integer AddRegistryObject(
		Assoc objects,
		Integer i,
		String objectType,
		String schemaName,
		String objectName,
		String installScriptName,
		String deleteScriptName,
		String description = "")
	
		Assoc item = Assoc.CreateAssoc()
	
		item.order = i
		item.DBObjectType = objectType
		item.SchemaName = schemaName
		item.DBObjectName = objectName
		item.FullDBObjectName = schemaName + "." + objectName
		item.Description = description
		item.CanInstall = true
		item.CanDrop = true
		item.InstallScriptName = installScriptName
		item.DeleteScriptName = deleteScriptName
	
		objects.(i) = item
	
		return i + 1
	end
	
	public function Assoc RunSQLScript(Object prgCtx, String scriptName, String schemaName, Boolean transaction = true)
		Assoc validateRes = .ValidateScriptName(scriptName)
		if !validateRes.ok
			return validateRes
		end
		
		if !.IsAllowedScriptName(scriptName, schemaName)
			return $KPODDM.err("SQL script is not allowed for KPODDM DB admin runner: %1", {scriptName})
		end
		
		String basePath = $Kernel.ModuleSubsystem.GetItem('KPODOCEXTENSION').PathPrefix() +
			'dbschema' + File.Separator() +
			'sql' + File.Separator() +
			'KPODDMdbSettings' + File.Separator()
			
		String scriptPath = basePath + .NormalizeScriptPath(scriptName)
			
		String sqlText = .GetScriptFromFile(scriptPath)
		if $KPODDM.isEmpty(sqlText)
			return $KPODDM.err("SQL script is empty or cannot be read: %1", {scriptName})
		end
		
		if .HasGoBatchSeparator(sqlText)
			return $KPODDM.err("SQL script contains GO batch separator. GO is not supported by KPODDM DB admin runner: %1", {scriptName})
		end
		
		sqlText = .SubstituteScriptParams(sqlText, schemaName)
		
		return $KPODDM.SQLUtils.execSQL(prgCtx, sqlText, transaction)
	end
	
	private function Boolean IsAllowedScriptName(String scriptName, String schemaName)
		Assoc DBObjectRegistry = .GetDBObjectRegistry(schemaName)
		
		Integer i
		for i = 1 to Length(DBObjectRegistry)
			Assoc item = DBObjectRegistry.(i)
	
			if scriptName == item.InstallScriptName
				return true
			end
	
			if scriptName == item.DeleteScriptName
				return true
			end
		end
		
		Assoc serviceScripts = .GetServiceScriptRegistry()
		
		if scriptName == serviceScripts.seedData
			return true
		end
		
		if scriptName == serviceScripts.runMigrations
			return true
		end
	
		return false
	end

	private function Assoc ValidateScriptName(String scriptName)
		if $KPODDM.isEmpty(scriptName)
			return $KPODDM.err("SQL script name is empty")
		end

		// Не разрешаем выход из папки dbschema/sql.
		if Str.Locate(scriptName, "..")
			return $KPODDM.err("Invalid SQL script name: %1", {scriptName})
		end

		// Не разрешаем абсолютные Windows-пути и диски C:\...
		if Str.Locate(scriptName, ":")
			return $KPODDM.err("Invalid SQL script name: %1", {scriptName})
		end

		// Не разрешаем абсолютные Unix/Windows-пути.
		if scriptName[1] == "/" || scriptName[1] ==  "\\"
			return $KPODDM.err("Invalid SQL script name: %1", {scriptName})
		end

		// Ограничиваем только sql-файлами.
		string ext = ".sql"
		if length(scriptName) < length(ext)
			return $KPODDM.err("Only .sql scripts are allowed: %1", {scriptName})
		end
		string scriptExt = scriptName[length(scriptName) - length(ext) + 1 : length(scriptName)]
		if Str.Lower(scriptExt) != ext
			return $KPODDM.err("Only .sql scripts are allowed: %1", {scriptName})
		end

		return $KPODDM.ok()
	end
	
	private function String NormalizeScriptPath(String scriptName)
		return Str.ReplaceAll(scriptName, "/", File.Separator())
	end
	
	private function String SubstituteScriptParams(String sqlText, String schemaName)
		return Str.ReplaceAll(sqlText, "%SCHEMA%", schemaName)
	end
	
	private function Boolean HasGoBatchSeparator(String sqlText)
		List lines = Str.Elements(sqlText, Str.EOL())
		Dynamic line
		String trimmedLine

		for line in lines
			trimmedLine = Str.Trim(Str.String(line))

			if Str.Upper(trimmedLine) == "GO"
				return true
			end
		end

		return false
	end
	
	private function String GetScriptFromFile(String fileName)
		String res = ""
		File fr = File.Open(fileName, File.ReadMode)
		Dynamic s

		if IsError(fr)
			return res
		end

		for (s = File.Read(fr); s != File.E_Eof; s = File.Read(fr))
			res += s + Str.EOL()
		end

		File.Close(fr)

		return res
	end
end
