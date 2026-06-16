package KPOINTEGRATIONS::RestAPIs2::Node

public Object category inherits KPOINTEGRATIONS::RestAPIs2::Node::RestAPIs2
	override	String	fAction = "category"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = { @prototypes,
			{'categoryID', IntegerType, 'categoryID', true}
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		objRef	prgCtx = self.fPrgCtx
		Assoc categoryData = .getCategory(prgCtx, self.fEnvelope.categoryID)
		.result(self, categoryData)
		return
	end
	
	public function Assoc getCategory( Object prgCtx, Integer CatID )
		
		Assoc	result
		Dynamic	attrData, AttrDef, item, cItem
		List	children = {}
		
		result.OK = true
		attrData = $LLIAPI.AttrUtil.AttrDefGet( prgCtx, CatID )
		
		if ( attrData.OK )
			
			String categoryName = AttrData.Definition.Name
			AttrDef = attrData.Definition
			for item in AttrDef.Children
				if( isFeature( item, 'Children') )
					children = List.setAdd( children, item )
					for cItem in item.Children
						children = List.setAdd(children, cItem)
					end
				else
					children = List.setAdd(children, item)
				end
			end
			return assoc{"ok": true, "errMsg": "", "name": categoryName, "attributes": children}
		else
			return assoc{"ok": false, "errMsg": "Attributes for this category isn't found."}
		end
	end
end
