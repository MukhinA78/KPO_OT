package KPODOCEXTENSION::AdminLLRequestHandler

public object DatabaseAdministration inherits KPODOCEXTENSION::AdminLLRequestHandler::AdminLLRequestHandler
	
	override boolean fEnabled = true
	override dynamic fHTMLFile = 'DatabaseAdministration.html'
	
	public assoc fResponse
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		object dbConnection = prgCtx.fDBConnect.fConnection
		
		integer i
		string query
		dynamic dbr
		assoc retVal
		
		if IsFeature(request, 'action') and IsDefined(request.action) and request.action != ''
			if IsFeature(request, 'table') and IsDefined(request.table) and request.table != ''
				if request.action == 'create'
					string docType = Str.Replace(request.table, 'EDPM_ATTRS_', '')
					if IsUndefined(docType) or Length(docType) == 0
						retVal.ok = false
						retVal.errMsg = 'Failed to get document type by table name'
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
					assoc docTypeInfo = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, docType, false, false)
					if !docTypeInfo.ok
						retVal.ok = false
						retVal.errMsg = docTypeInfo.errMsg
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
					integer templateId = docTypeInfo.templateInfo.Attr_TemplateID
					if IsUndefined(templateId) or templateId == 0
						retVal.ok = false
						retVal.errMsg = 'Failed to get document template id by code'
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
					dynamic templateNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, templateId)
					if IsError(templateNode)
						retVal.ok = false
						retVal.errMsg = Error.ErrorToString(templateNode)
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
					assoc templateCategs = $LLIAPI.LLNodeSubsystem.GetItem(templateNode.pSubType).NodeCategoriesGet(templateNode)
					if !templateCategs.ok
						retVal.ok = false
						retVal.errMsg = templateCategs.errMsg
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
					list cat
					string columns = ''
					for cat in Assoc.Keys(templateCategs.AttrData.fData)
						dynamic catAttrs = KPODOCEXTENSION::Utils::SysUtils.getCatAttrs(dbConnection, cat[1])
						record attr
						for attr in catAttrs
							columns += '"' + attr.ATTRNAME + '"'
							columns += (attr.ATTRTYPE == 600) ? " numeric(10,0), " : " nvarchar(255), "
						end
					end
					if Length(columns) > 0
						query = Str.Format(
							"CREATE TABLE %1 ( " + 
							"OWNERID bigint NOT NULL, " + 
							"PARENTID bigint NOT NULL, " + 
							"DATAID bigint NOT NULL, " + 
							"MAJOR bigint, " + 
							"MINOR bigint, " + 
							"%2 CONSTRAINT %1_PK PRIMARY KEY (OWNERID, PARENTID, DATAID ASC))", request.table, columns
						)
						dbr = CAPI.Exec(dbConnection, query)
						if IsError(dbr)
							retVal.ok = false
							retVal.errMsg = Error.ErrorToString(dbr)
							KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
							return undefined
						end
					end
				elseif request.action == 'delete'
					query = Str.Format("DROP TABLE %1", request.table)
					dbr = CAPI.Exec(dbConnection, query)
					if IsError(dbr)
						retVal.ok = false
						retVal.errMsg = Error.ErrorToString(dbr)
						KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
						return undefined
					end
				end
				retVal.ok = true
				KPODOCEXTENSION::Utils::SysUtils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
				return undefined
			end
		end
		
		list tNames = {
			'EDPM_ATTRS_CON1'
		}
		for i = 1 to Length(tNames)
			query = Str.Format(
				"select TABLE_NAME from INFORMATION_SCHEMA.TABLES " + 
				"where TABLE_NAME = %1", Str.SQLString(tNames[i])
			)
			dbr = CAPI.Exec(dbConnection, query)
			if IsNotError(dbr)
				.fResponse.(i) = Assoc.CreateAssoc()
				.fResponse.(i).name = tNames[i]
				.fResponse.(i).status = (Length(dbr) == 1) ? 'present' : 'missing'
				.fResponse.(i).action = (Length(dbr) == 1) ? 'delete' : 'create'
			end
		end
		
		return undefined
	end
	
end
