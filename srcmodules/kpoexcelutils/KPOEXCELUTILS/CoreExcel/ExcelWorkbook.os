package KPOEXCELUTILS::CoreExcel

public object ExcelWorkbook inherits KPOEXCELUTILS::KpoexcelutilsRoot
	
	object wb
	
	public function Assoc openFile( String fileName )
		Dynamic d = JavaObject.new( "ru.terralink.otexcelutils.OTExcelWorkbook", {} )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		.wb = d
		d = .wb.invokeMethod( "openFile", { fileName } )
		status = .checkJavaError( d )
		if ( !status.ok )
			.wb = Undefined
		end
		return status
	end
	
	public function Assoc createWorkbook()
		Dynamic d = JavaObject.new( "ru.terralink.otexcelutils.OTExcelWorkbook", {} )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		.wb = d
		d = .wb.invokeMethod( "createWorkbook", {} )
		status = .checkJavaError( d )
		if ( !status.ok )
			.wb = Undefined
		end
		return status
	end
	
	public function Assoc saveWorkbookToFile( String filePath )
		Dynamic d = .wb.invokeMethod( "saveWorkbookToFile", { filePath } )
		return .checkJavaError( d )
	end
	
	private function boolean checkIfInitialized()
		return IsDefined( .wb )
	end
	
	public function Assoc getSheetsList()
		Dynamic d = .wb.invokeMethod( "getSheetsList", {} )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		return .checkResultObject( d, 'sheets' )
	end
	
	public function Assoc getSheetIndex( String sheetName, Boolean createIfNotExist = false )
		Dynamic d = .wb.invokeMethod( "getSheetIndex", { sheetName } )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		status = .checkResultObject( d, 'sheetIndex', IntegerType )
		if ( !status.ok && createIfNotExist )
			return .createSheet( sheetName )
		end
		return status
	end
	
	public function Assoc createSheet( String sheetName )
		// https://poi.apache.org/apidocs/org/apache/poi/ss/util/WorkbookUtil.html#createSafeSheetName(java.lang.String)
		Dynamic d = .wb.invokeMethod( "createSheet", { sheetName } )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		return .getSheetIndex( sheetName )
	end
	
	public function Assoc getBorderAroundStyleProps( String align = undefined )
		return Assoc{ "border": Assoc{ "around": 1, "color": "BLACK" }, "align": align, "wrap": true }
	end
	
	//align = left/right/center/justify
	public function Assoc getBorderAroundStyle( String align = undefined )
		Assoc style = .getBorderAroundStyleProps( align )
		return .createCellStyle( style )
	end
	
	//align = left/right/center/justify
	public function Assoc getBorderAroundDateStyle( String align = 'right' )
		Assoc style = .getBorderAroundStyleProps( align )
		style.( "format" ) = Assoc{ "type": "date", "template": "dd-MMM-yyyy" }
		return .createCellStyle( style )
	end
	
	//align = left/right/center/justify
	public function Assoc getBorderAroundBoldStyle( String align = undefined )
		Assoc style = .getBorderAroundStyleProps( align )
		style.( "font" ) = Assoc{ "bold": true }
		return .createCellStyle( style )
	end
	
	/**
	* styleProps See setStyleProperties
	*/
	public function Assoc createCellStyle( Assoc styleProps )
		Dynamic d = .wb.invokeMethod( "createCellStyle", { styleProps } )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		status.style = d
		return status
	end
	
	/*
	 * 
	 * @param style
	 * @param props
	 *            {
	 *            font:
	 *                {
	 *                bold:boolean,
	 *                italic:boolean,
	 *                underline:boolean,
	 *                size:int,
	 *                color:,
	 *                font-family:string
	 *                },
	 *            border:
	 *                {
	 *                around:int,
	 *                top:int,
	 *                right:int,
	 *                bottom:int,
	 *                left:int
	 *                color:
	 *                },
	 *            background:,
	 *            align:left,right,center,justify,
	 *            valign:top,bottom,center,justify,distributed,
	 *            format:
	 *                {
	 *                type:DATE/NUMBER/TEXT/GENERAL
	 *                isNumber:boolean
	 *                isText:boolean
	 *                template:string
	 *                }
	 *            wrap:boolean,
	 *            rotation:short
	 *            }
	 * 
	 * @return
	 */
	
	public function Assoc setStyleProperties( Dynamic style, Assoc styleProps )
		Dynamic d = .wb.invokeMethod( "setStyleProperties", { style, styleProps } )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		status.style = d
		return status
	end
	
	public function Assoc setCellStyle( Integer sheet, Integer row, Integer col, Dynamic style )
		Dynamic d = .wb.invokeMethod( "setCellStyle", { sheet, row, col, style } )
		return .checkJavaError( d )
	end
	
	public function Assoc autoSizeColumn( Integer sheet, Integer col )
		Dynamic d = .wb.invokeMethod( "autoSizeColumn", { sheet, col } )
		return .checkJavaError( d )
	end
	
	public function Assoc setColWidth( Integer sheet, Integer col, Integer width)
		Dynamic d = .wb.invokeMethod( "setColWidth", { sheet, col, width } )
		return .checkJavaError( d )
	end
	
	public function Assoc setRowHeight( Integer sheet, Integer row, Integer height)
		Dynamic d = .wb.invokeMethod( "setRowHeight", { sheet, row, height } )
		return .checkJavaError( d )
	end
	
	public function Assoc mergeCells(Integer sheetNum, Integer firstRow,Integer lastRow, Integer firstCol,Integer lastCol)
		Dynamic d = .wb.invokeMethod( "mergeCells", { sheetNum,  firstRow, lastRow,  firstCol, lastCol } )
		return .checkJavaError( d )
	end
	
	public function Assoc setCellValue(
		Integer		sheet,
		Integer		row,
		Integer		col,
		Dynamic		value,
		Assoc		props = undefined )
		
		if ( IsDefined( value ) && DateType == Type( value ) && IsUndefined( props ) )
			// http://docs.oracle.com/javase/8/docs/api/java/time/format/DateTimeFormatter.html#ISO_LOCAL_DATE_TIME
			value = Date.DateToString( value, '%Y-%m-%dT%H:%M:%S' )
			props = Assoc{ "isDate": TRUE }
		end
		Dynamic d = .wb.invokeMethod(
							"setCellValue",
							IsDefined( props ) ? 
							{ sheet, row, col, value, props } : 
							{ sheet, row, col, value } )
		return .checkJavaError( d )
	end
	
	public function Assoc setCellHyperlink(
		Integer		sheet,
		Integer		row,
		Integer		col,
		String		url,
		String		displayValue = undefined )
		
		Dynamic d = .wb.invokeMethod(
							"setCellHyperlink",
							isDefined( displayValue ) ? 
							{ sheet, row, col, url, displayValue } : 
							{ sheet, row, col, url } )
		return .checkJavaError( d )
	end
	
	public function Object getCellValue( Integer sheet, Integer row, Integer col )
		Dynamic d = .wb.invokeMethod( "getCellValue", { sheet, row, col } )
		Assoc status = .checkJavaError( d )
		if ( !status.ok )
			return status
		end
		status.value = d
		return status
	end
	
	public function freezePane(Integer sheet, Integer col, Integer row)
		Dynamic d = .wb.invokeMethod( "freezePane", { sheet, col, row } )
		return .checkJavaError( d )
	end
	
	public function hideColumns(Integer sheet, Integer firstCol, Integer lastCol)
		Dynamic d = .wb.invokeMethod( "hideColumns", { sheet, firstCol, lastCol } )
		return .checkJavaError( d )
	end
	
	public function setDropDownListToRange(Integer sheet, Integer firstRow, Integer lastRow, Integer firstCol, Integer lastCol, List values)
		Dynamic d = .wb.invokeMethod( "setDropDownListToRange", { sheet, firstRow, lastRow, firstCol, lastCol, values } )
		return .checkJavaError( d )
	end
	
	private function Assoc checkJavaError( Dynamic e )
		Assoc res	
		if ( IsError( e ) )
			Dynamic errStack = JavaObject.GetErrorStack()
			String s, stackTrace = ""
			for s in errStack
				stackTrace += s + Str.CR
				echo( s )
			end
			res.ok = false
			res.errMsg = Error.ErrorToString( e )
			res.stackTrace = stackTrace
		else
			res.ok = true
		end
		return res
	end
	
	private function Assoc checkResultObject( Dynamic r, String key = 'value', Dynamic rType = undefined )
		Assoc res = .checkJavaError( r )
		if ( res.ok && IsUndefined( r ) )
			res.ok = false
			res.errMsg = 'Java method result is NULL'
		end
		if ( res.ok && IsDefined( rType ) && rType != Type( r ) )
			res.ok = false
			res.errMsg = 'Java method returned non-expected type'
		end
		if ( res.ok )
			res.( key ) = r
		end
		return res
	end
	
end
