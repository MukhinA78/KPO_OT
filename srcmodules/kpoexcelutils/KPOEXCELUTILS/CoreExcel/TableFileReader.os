package KPOEXCELUTILS::CoreExcel

public object TableFileReader inherits KPOEXCELUTILS::KpoexcelutilsRoot
	
	function Assoc openFile(String fileName)
		assoc res
		res.ok = true
		return res
	end
	
	function Assoc readNextRow()
		assoc res
		res.ok = true
		res.row = {}
		return res
	end
	
	function Assoc closeFile()
		assoc res
		res.ok = true
		OS.Delete(this)
		return res
	end
	
end
