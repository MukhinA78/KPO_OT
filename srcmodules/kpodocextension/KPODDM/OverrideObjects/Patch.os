package KPODDM::OverrideObjects

public object Patch inherits KPODDM::KPODDMRoot
	
	public function assoc WrapScript(object obj, string scriptName, script scriptContent)
		if !OS.ReadOnly(obj)
			return $KPODDM.err('Object''s ospace is unlocked')
		end
		
		string oldName = str.format("%1_old", scriptName)
		OS.addFeature(obj, oldName) 
		obj.(oldName) = obj.(scriptName)
		obj.(scriptName) = scriptContent
		
		return $KPODDM.ok()
	end
	
	public function assoc WrapNewScript(object obj, string scriptName, script scriptContent)
		if !OS.ReadOnly(obj)
			return $KPODDM.err('Object''s ospace is unlocked')
		end
		
		OS.addFeature(obj, scriptName)
		obj.(scriptName) = scriptContent
		return $KPODDM.ok()
	end
end
