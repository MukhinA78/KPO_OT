package ru.terralink.otexcelutils;

import java.awt.Color;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CreationHelper;
import org.apache.poi.ss.usermodel.DataValidation;
import org.apache.poi.ss.usermodel.DataValidationConstraint;
import org.apache.poi.ss.usermodel.DataValidationHelper;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.ss.util.CellRangeAddressList;
import org.apache.poi.ss.util.RegionUtil;
import org.apache.poi.ss.util.WorkbookUtil;
import org.apache.poi.xssf.streaming.SXSSFSheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.apache.poi.xssf.usermodel.DefaultIndexedColorMap;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFColor;
import org.apache.poi.xssf.usermodel.XSSFFont;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import ru.terralink.otexcelutils.utils.*;


/**
 *
 * @author xecmadmin
 */
public class OTExcelWorkbook {
	
	private static final String COLOR= "color";
	
	Workbook wb;
	
	public void openFile(String fileName) throws OTExcelException {
		try {
			// https://poi.apache.org/spreadsheet/
			wb = new XSSFWorkbook(new FileInputStream(fileName));
		} catch (IOException ex) {
			throw new OTExcelException(String.format("Could not open file '%s'", fileName));
		}
	}

	public void createWorkbook() {
		// https://poi.apache.org/spreadsheet/
		wb = new SXSSFWorkbook();
	}

	public void saveWorkbookToFile(String filePath) throws OTExcelException {
		checkIfInitialized();
		OutputStream os;
		try {
			os = new FileOutputStream(filePath);
		} catch (FileNotFoundException ex) {
			throw new OTExcelException(String.format("Could not create/open file '%s'", filePath));
		}
		ExcelUtils.writeWorkbook(wb, os);
	}


	private void checkIfInitialized() throws OTExcelException {
		if (wb == null) {
			throw new OTExcelException("Workbook not initialized");
		}
	}


	public Map<Integer, String> getSheetsList() throws OTExcelException {
		checkIfInitialized();
		final Map<Integer, String> result = new HashMap<>();
		for (int i = 0; i < wb.getNumberOfSheets(); i++) {
			result.put(i, wb.getSheetName(i));
		}
		return result;
	}

	public Integer getSheetIndex(String sheetName) throws OTExcelException {
		checkIfInitialized();
		// https://poi.apache.org/apidocs/org/apache/poi/ss/util/WorkbookUtil.html#createSafeSheetName(java.lang.String)
		final Sheet sheet = wb.getSheet(WorkbookUtil.createSafeSheetName(sheetName));
		return sheet != null ? wb.getSheetIndex(sheet) : null;
	}

	public Sheet createSheet(String sheetName) throws OTExcelException {
		checkIfInitialized();
		// https://poi.apache.org/apidocs/org/apache/poi/ss/util/WorkbookUtil.html#createSafeSheetName(java.lang.String)
		return wb.createSheet(WorkbookUtil.createSafeSheetName(sheetName));
	}


	public Object getCellValue(int sheetNum, int row, int col) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		return getCellValue(sheet, row, col);
	}

	public void setCellValue(int sheetNum, int row, int col, Object value) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		setCellValue(sheet, row, col, value);
	}

	public void setCellValue(int sheetNum, int row, int col, Object value, Map<String, Object> props) throws OTExcelException, ParseException {
		

		final boolean condition = props != null && props.get("isDate") != null && (boolean) props.get("isDate");
		if (condition) {
			// http://docs.oracle.com/javase/8/docs/api/java/time/format/DateTimeFormatter.html#ISO_LOCAL_DATE_TIME
			final String parseFormat = props.get("parseFormat") != null ? (String) props.get("parseFormat") : "yyyy-MM-dd'T'HH:mm:ss";

			final SimpleDateFormat parser = new SimpleDateFormat(parseFormat);
			final Date date = parser.parse((String) value);
			value = date;
		}
		
		setCellValue(sheetNum, row, col, value);
	}


	public Object getCellValue(Sheet sheet, int row, int col) {
		final Cell cell = ExcelUtils.getCell(sheet, col, row);
		if (cell == null) {
			return null;
		}

		switch (cell.getCellType()) {
		
			case STRING:
			case FORMULA:
				return cell.getStringCellValue();
			case NUMERIC:
				return cell.getNumericCellValue();
			case BOOLEAN:
				return cell.getBooleanCellValue();
			default:
				break;
			}
		return null;
	}

	public void setCellValue(Sheet sheet, int row, int col, Object value) {
		if (value == null || String.class.isAssignableFrom(value.getClass())) {
			final String s = (String) value;
			ExcelUtils.setCellValue(sheet, col, row, s);
		} else if (Double.class.isAssignableFrom(value.getClass())) {
			final Double d = (Double) value;
			ExcelUtils.setCellValue(sheet, col, row, d);
		} else if (Integer.class.isAssignableFrom(value.getClass())) {
			final Integer i = (Integer) value;
			ExcelUtils.setCellValue(sheet, col, row, i);
		} else if (Date.class.isAssignableFrom(value.getClass())) {
			final Date d = (Date) value;
			ExcelUtils.setCellValue(sheet, col, row, d);
		}
	}


	public void setCellHyperlink(int sheetNum, int row, int col, String url) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		ExcelUtils.setCellHyperlink(sheet, col, row, url);
	}

	public void setCellHyperlink(int sheetNum, int row, int col, String url, String displayValue) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		ExcelUtils.setCellValue(sheet, col, row, displayValue);
		ExcelUtils.setCellHyperlink(sheet, col, row, url);
	}
	public void mergeCells(int sheetNum, int firstRow,int lastRow, int firstCol,int lastCol)  {
		final Sheet sheet=wb.getSheetAt(sheetNum);
		final CellRangeAddress range = new CellRangeAddress(firstRow,lastRow,firstCol,lastCol);
		sheet.addMergedRegion(range);		
	}
	@SuppressWarnings("rawtypes")
	public void setRowValues(int sheetNum, int rowNum, int colNum, List values) {
		
		setRowValues(sheetNum, rowNum,colNum, values, null);
	}
	
	@SuppressWarnings({ "rawtypes", "unchecked" })
	public void setRowValues(int sheetNum, int rowNum,int colNum, List values, List styles) {
		
		final Sheet sheet=wb.getSheetAt(sheetNum);
		if (values!=null && !values.isEmpty() && !List.class.isAssignableFrom(values.get(0).getClass())) {
			
			final List tl=values;
			values=new ArrayList(1);
			values.add(tl);
		}
		
		final List<List> rowsData=values;
		for(List rowData:rowsData) {
			Row row;
			row = sheet.getRow(rowNum);
			if(row==null) {
				row=sheet.createRow(rowNum);
			}
			int col=colNum;
			for(Object value:rowData) {
				
				setSellValue(row, col, value, styles);
				col++;
			}
			rowNum++;
		}
		
	}
	
	@SuppressWarnings("rawtypes")
	private void setSellValue(Row row, int col, Object value, List styles) {
		
		final Cell cell=ExcelUtils.getCellForInsert(row, col);
		if (value==null||String.class.isAssignableFrom(value.getClass())) {
			final String s = (String) value;
			cell.setCellValue(s);
		} else if (Integer.class.isAssignableFrom(value.getClass())) {
			final Integer i = (Integer) value;
			cell.setCellValue(i);
		} else if (Double.class.isAssignableFrom(value.getClass())) {
			final Double d = (Double) value;
			cell.setCellValue(d);
		}
		if(styles!=null){
			cell.setCellStyle((CellStyle) styles.get(col));
		}
	}
	
	public void setColWidth(int sheetNum,int col,int width) throws OTExcelException{
		if (width<=0){
			autoSizeColumn(sheetNum, col);
			return;
		}
		final Sheet sheet = wb.getSheetAt(sheetNum);
		sheet.setColumnWidth(col, width);
	}

	public void setRowHeight(int sheetNum, int rowNum, int height) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		Row row = sheet.getRow(rowNum);
		if (row == null) {
			row = sheet.createRow(rowNum);
		}
		row.setHeight((short) height);
	}
			
	public CellStyle getCellStyle(int sheetNum, int row, int col) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		return ExcelUtils.getCellStyle(sheet, col, row);
	}

	public void setCellStyle(int sheetNum, int row, int col, CellStyle style) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		ExcelUtils.setCellStyle(sheet, col, row, style);
		
		for (int i = 0; i < sheet.getNumMergedRegions(); i++) {
			CellRangeAddress range = sheet.getMergedRegion(i);
			if (range.isInRange(row, col)) {
				RegionUtil.setBorderTop(style.getBorderTop(), range, sheet);
				RegionUtil.setBorderBottom(style.getBorderBottom(), range, sheet);
				RegionUtil.setBorderLeft(style.getBorderLeft(), range, sheet);
				RegionUtil.setBorderRight(style.getBorderRight(), range, sheet);
				
				RegionUtil.setTopBorderColor(style.getTopBorderColor(), range, sheet);
				RegionUtil.setBottomBorderColor(style.getBottomBorderColor(), range, sheet);
				RegionUtil.setLeftBorderColor(style.getLeftBorderColor(), range, sheet);
				RegionUtil.setRightBorderColor(style.getRightBorderColor(), range, sheet);
			}
		}
	}


	public CellStyle createCellStyle(Map<String, Object> props) {
		final XSSFCellStyle style = (XSSFCellStyle) ExcelStyleUtils.createEmptyStyle(wb);
		setStyleProperties(style, props);
		return style;
	}

	/**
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
	@SuppressWarnings("unchecked")
	public XSSFCellStyle setStyleProperties(XSSFCellStyle style, Map<String, Object> props) {
		short n;
		XSSFColor color;

		final Map<String, Object> fontProps = (Map<String, Object>) props.get("font");
		if (fontProps != null) {
			// Safe modify style font through cloning
			final Font font = ExcelStyleUtils.cloneExcelFont(wb, wb.getFontAt(style.getFontIndex()));
			style.setFont(font);
			
			setFont(fontProps, font);
		}

		final Map<String, Object> borderProps = (Map<String, Object>) props.get("border");
		if (borderProps != null) {
			
			setBorder(borderProps, style);
		}
		
		final String align = (String) props.get("align");
		if (align != null) {
			switch (align.toLowerCase()) {
			case "right":
				style.setAlignment(HorizontalAlignment.RIGHT);
				break;
			case "center":
				style.setAlignment(HorizontalAlignment.CENTER);
				break;
			case "justify":
				style.setAlignment(HorizontalAlignment.JUSTIFY);
				break;
			default:
				style.setAlignment(HorizontalAlignment.LEFT);
				break;
			}
		}

		final String valign = (String) props.get("valign");
		if (valign != null) {
			switch (valign.toLowerCase()) {
			case "top":
				style.setVerticalAlignment(VerticalAlignment.TOP);
				break;
			case "center":
				style.setVerticalAlignment(VerticalAlignment.CENTER);
				break;
			case "justify":
				style.setVerticalAlignment(VerticalAlignment.JUSTIFY);
				break;
			case "distributed":
				style.setVerticalAlignment(VerticalAlignment.DISTRIBUTED);
				break;
			default:
				style.setVerticalAlignment(VerticalAlignment.BOTTOM);
				break;
			}
		}
		
		if (props.get("background") != null) {
			try{
				n = IndexedColors.valueOf((String) props.get("background")).getIndex();
				style.setFillForegroundColor(n);
			}catch(Exception e){
				
				color = new XSSFColor((Color.decode((String) props.get(COLOR))), new DefaultIndexedColorMap());
				style.setFillForegroundColor(color);
			}
			
			style.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		}
		
		final Map<String, Object> formatProps = (Map<String, Object>) props.get("format");
		if (formatProps != null && formatProps.get("template") != null) {
			final String template = (String) formatProps.get("template");
			/** switch (((String) (formatProps.get("type") != null ? formatProps.get("type") : CellFormatType.GENERAL)).toLowerCase()) {
			// case "date": break;
			// case "number": break;
			// case "text": break;
			default:
			*/
				final CreationHelper createHelper = wb.getCreationHelper();
				style.setDataFormat(createHelper.createDataFormat().getFormat(template));
			/**	break;
			}*/
		}
		
		if (props.get("wrap") != null) {
			style.setWrapText((boolean) props.get("wrap"));
		}

		if (props.get("rotation") != null) {
			Object rotation = props.get("rotation");
			if (rotation instanceof Number) {
				style.setRotation(((Number) rotation).shortValue());
			} else if (rotation instanceof String) {
				try {
					style.setRotation(Short.parseShort((String) rotation));
				} catch (NumberFormatException e) {
					// ignore
				}
			} else if (rotation instanceof Boolean && (Boolean) rotation) {
				style.setRotation((short) 255);
			}
		}
		
		return style;
	}
	private void setBorder(Map<String, Object> borderProps, XSSFCellStyle style) {
		
		short n;
		XSSFColor color;
		if (borderProps.get("around") != null) {
			/** n = ((Number) borderProps.get("around")).shortValue();*/
			style.setBorderTop(BorderStyle.THIN);
			style.setBorderRight(BorderStyle.THIN);
			style.setBorderBottom(BorderStyle.THIN);
			style.setBorderLeft(BorderStyle.THIN);
		}
		if (borderProps.get("top") != null) {
			/** n = ((Number) borderProps.get("top")).shortValue();*/
			style.setBorderTop(BorderStyle.THIN);
		}
		if (borderProps.get("right") != null) {
			/** n = ((Number) borderProps.get("right")).shortValue();*/
			style.setBorderRight(BorderStyle.THIN);
		}
		if (borderProps.get("bottom") != null) {
			/** n = ((Number) borderProps.get("bottom")).shortValue();*/
			style.setBorderBottom(BorderStyle.THIN);
		}
		if (borderProps.get("left") != null) {
			/** n = ((Number) borderProps.get("left")).shortValue();*/
			style.setBorderLeft(BorderStyle.THIN);
		}
		if (borderProps.get(COLOR) != null) {
			try{
				n = IndexedColors.valueOf((String) borderProps.get(COLOR)).getIndex();
				style.setTopBorderColor(n);
				style.setRightBorderColor(n);
				style.setBottomBorderColor(n);
				style.setLeftBorderColor(n);
			} catch (Exception e) {
				
				color = new XSSFColor((Color.decode((String) borderProps.get(COLOR))), new DefaultIndexedColorMap());
				style.setTopBorderColor(color);
				style.setRightBorderColor(color);
				style.setBottomBorderColor(color);
				style.setLeftBorderColor(color);
			}
			
		}
	}
	
	private void setFont(Map<String, Object> fontProps, Font font) {
		
		boolean b;
		short n;
		XSSFColor color;
		
		if (fontProps.get("bold") != null) {
			b = (boolean) fontProps.get("bold");
			font.setBold(b);
		}
		if (fontProps.get("italic") != null) {
			b = (boolean) fontProps.get("italic");
			font.setItalic(b);
		}
		if (fontProps.get("strikeout") != null) {
			b = (boolean) fontProps.get("strikeout");
			font.setStrikeout(b);
		}
		if (fontProps.get("underline") != null) {
			b = (boolean) fontProps.get("underline");
			font.setUnderline(b ? Font.U_SINGLE : Font.U_NONE);
		}
		if (fontProps.get("size") != null) {
			n = ((Number) fontProps.get("size")).shortValue();
			font.setFontHeightInPoints(n);
		}
		if (fontProps.get("font-family") != null) {
			font.setFontName((String) fontProps.get("font-family"));
		}
		if (fontProps.get(COLOR) != null) {
			try{
				n = IndexedColors.valueOf((String) fontProps.get(COLOR)).getIndex();
				font.setColor(n);
			}catch(Exception e){
				
				color = new XSSFColor((Color.decode((String) fontProps.get(COLOR))), new DefaultIndexedColorMap());
				((XSSFFont)font).setColor(color);
			}
			font.setColor(IndexedColors.valueOf((String) fontProps.get(COLOR)).getIndex());
		}
	}

	public void autoSizeColumn(int sheetNum, int col) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		((SXSSFSheet)sheet).trackAllColumnsForAutoSizing();
		sheet.autoSizeColumn(col);
		
		double maxRequiredWidth = 0;
		
		for (Row row : sheet) {
			Cell cell = row.getCell(col);
			if (cell != null) {
				CellStyle style = cell.getCellStyle();
				if (style != null && style.getRotation() != 0) {
					String s = cell.toString();
					if (s.length() > 0) {
						float rowHeight = row.getHeightInPoints();
						if (rowHeight <= 0) {
							rowHeight = sheet.getDefaultRowHeightInPoints();
						}
						
						if (rowHeight <= 0) {
							rowHeight = 12.75f;
						}
						
						float fontHeight = 10f; 
						try {
							Font font = wb.getFontAt(style.getFontIndex());
							if (font != null) {
								fontHeight = font.getFontHeightInPoints();
							}
						} catch(Exception e) {
							
						}
						
						// Estimate lines based on text length and vertical space
						// Use factor 0.8 to be safe (padding/spacing)
						double charsPerLine = (rowHeight / fontHeight) * 0.8;
						if (charsPerLine < 1.0) charsPerLine = 1.0;
						
						int lines = (int) Math.ceil(s.length() / charsPerLine);
						
						// Calculate required width based on font height
						// 30 is an empirical factor to convert font height to column width units
						double requiredWidth = lines * fontHeight * 35;
						
						if (requiredWidth > maxRequiredWidth) {
							maxRequiredWidth = requiredWidth;
						}
					}
				}
			}
		}

		if (maxRequiredWidth > 0) {
			int width = sheet.getColumnWidth(col);
			if (width < maxRequiredWidth) {
				sheet.setColumnWidth(col, (int) maxRequiredWidth);
			}
		}
	}

	public void freezePane(int sheetNum, int colSplit, int rowSplit) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		sheet.createFreezePane(colSplit, rowSplit);
	}

	public void setDropDownList(int sheetNum, int row, int col, List<String> values) throws OTExcelException {
		setDropDownListToRange(sheetNum, row, row, col, col, values);
	}

	public void setDropDownListToRange(int sheetNum, int firstRow, int lastRow, int firstCol, int lastCol, List<String> values) throws OTExcelException {
		checkIfInitialized();
		if (values == null || values.isEmpty()) {
			throw new OTExcelException("Drop-down values list must not be empty");
		}

		final int startRow = Math.min(firstRow, lastRow);
		final int endRow   = Math.max(firstRow, lastRow);
		final int startCol = Math.min(firstCol, lastCol);
		final int endCol   = Math.max(firstCol, lastCol);

		final XSSFSheet targetSheet = (wb instanceof SXSSFWorkbook)
				? ((SXSSFWorkbook) wb).getXSSFWorkbook().getSheetAt(sheetNum)
				: (XSSFSheet) wb.getSheetAt(sheetNum);

		final DataValidationHelper validationHelper = targetSheet.getDataValidationHelper();
		final DataValidationConstraint constraint = validationHelper.createExplicitListConstraint(values.toArray(new String[0]));
		final CellRangeAddressList addressList = new CellRangeAddressList(startRow, endRow, startCol, endCol);
		final DataValidation validation = validationHelper.createValidation(constraint, addressList);

		validation.setSuppressDropDownArrow(true);
		validation.setShowErrorBox(true);

		targetSheet.addValidationData(validation);
	}

	public void hideColumn(int sheetNum, int col) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);
		sheet.setColumnHidden(col, true);
	}

	public void hideColumns(int sheetNum, int firstCol, int lastCol) throws OTExcelException {
		checkIfInitialized();
		final Sheet sheet = wb.getSheetAt(sheetNum);

		int start = firstCol;
		int end = lastCol;
		if (start > end) {
			start = lastCol;
			end = firstCol;
		}

		for (int col = start; col <= end; col++) {
			sheet.setColumnHidden(col, true);
		}
	}
}
