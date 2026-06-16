package KPOEXCELUTILS::CoreExcel

public object ExcelTableFileReader inherits KPOEXCELUTILS::CoreExcel::TableFileReader
	
	Dynamic	data = undefined
	Integer	lastRow = 0
	
	override function Assoc closeFile()
		Assoc res
		res.ok = true
		OS.Delete(this)
		return res
	end
	
	override function Assoc openFile(String fileName)
		Assoc	res,
				status = .parseExcelData( fileName )
		if (!status.ok)
			return status
		end
		.data = status.result.data
		.lastRow = 0
		res.ok = true
		return res
	end
	
	override function Assoc readNextRow()
		Assoc res
		.lastRow += 1
		res.ok = true
		if (length(.data) >= .lastRow)
			res.row = .data[.lastRow]
		else
			res.row = Undefined
		end
		Integer i, len	= length(res.row)
		for ( i = 1; i <= len; i += 1 )
			if ( type( res.row[ i ] ) == StringType )
				res.row[ i ] = Str.trim( res.row[ i ] )
			end
		end
		return res
	end
	
	function Assoc parseExcelData(String filename)
		Assoc res
		String errFunc = "ExcelTableFileReader.parseExcelData"
		Dynamic d = JavaObject.InvokeStaticMethod(
						"ru.terralink.otexcelutils.OTExcelManager",
						"parseTableExcel",
						{filename})
		if IsError(d)
			String s, stackTrace = ""
			Dynamic errStack = JavaObject.GetErrorStack()
			for s in errStack
				stackTrace += s + Str.CR
				echo( s )
			end
			res.ok = false
			res.errMsg = Error.ErrorToString(d) + " " + errFunc
			res.stackTrace = stackTrace
			return res
		end
		res.ok = true
		res.result = d
		return res
	end
	
end
