package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaryData inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "getDictionaryData"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes,
			{'dict_id'			, IntegerType	, 'Dictionary id'	, true	, undefined},
			{'dict_table'		, StringType	, 'Table name'		, false	, undefined},
			//{'filters'		, Assoc.AssocType	, 'filters'		, true	, undefined},
			{'pk'				, StringType	, 'Table PK'		, false	, undefined},
			{'page'			, IntegerType	, 'number page'		, true	, undefined},
			{'limit'			, IntegerType	, 'limit page'		, true	, undefined},
			{'attribute_value'	, IntegerType	, 'attribute value'	, true	, undefined}}
			
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		
		integer i, dict_id = self.fEnvelope.dict_id,
				page = self.fEnvelope.page,
				limit = self.fEnvelope.limit,
				attribute_value = self.fEnvelope.attribute_value
		dynamic	filters_data = self.fEnvelope.filters
		if (Type(self.fEnvelope.filters) == StringType)
			
			filters_data = Web.FromJSON(self.fEnvelope.filters)
		end
		string pk = self.fEnvelope.pk 
		
		assoc	colData = $KPODICTIONARIES.CSUIUItils.getDictionaryColumns(prgCtx, dict_id, pk)
		recarray filters = RecArray.Create({"name", "value","xtype"})
		for (i = 1; i<=Length(colData.data.columns); i+=1)
			string key = colData.data.columns[i].name
			dynamic val = filters_data.(key)
			if (!!val)
				RecArray.AddRecord(filters, {\
					key, \
					filters_data.(key), \
					colData.data.columns[i].type \
				})
			end
		end
		
		string cascadeSql
		if (IsFeature(self.fEnvelope, 'cascadeAttrsParemeters'))
			
			dynamic cascadeAttrsParemeters = Web.FromJSON(self.fEnvelope.cascadeAttrsParemeters)
			assoc cascadeSqlData = $KPODICTIONARIES.CascadeUtils.GetCascadeAttrSQL(prgCtx, cascadeAttrsParemeters)
			if(cascadeSqlData.ok)
				
				cascadeSql = cascadeSqlData.data
			end
		end
		
		assoc	data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(
			prgCtx, \//1
			dict_id, \//2
			colData.data.dict_type, \//3
			colData, \//4
			page, \//5
			limit, \//6
			filters, \//7
			undefined, \//sortData, //8
			"",//.Url(), \//9
			Undefined, \//10
			true, \//r.IsAttribute, //11
			false, \//r.IsSearch, //12
			attribute_value, \//13
			(cascadeSql)?cascadeSql:undefined \//14
			)
		 
		.result(self, "", data)
	end
end