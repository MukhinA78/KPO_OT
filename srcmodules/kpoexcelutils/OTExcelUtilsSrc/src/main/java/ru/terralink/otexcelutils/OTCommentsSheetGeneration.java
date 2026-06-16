package ru.terralink.otexcelutils;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Sheet;

import ru.terralink.otexcelutils.utils.*;
import ru.terralink.otexcelutils.styles.*;

/**
 *
 * @author dmadmin
 */
public class OTCommentsSheetGeneration {
	
	private static final String DISPLAY_NAME = "display_name";
	
	OTCommentsSheetGeneration(){
		
	}
	/**
	 * Выгрузка данных в excel
	 *
	 * @param columns
	 *            колонки справочника.Каждая колонка содержит поля<br>
	 *            name - название поля справочника <br>
	 *            display_name - отображаемое название столбца <br>
	 *            width - ширина столбца (может отсутствовать) data_type -
	 *            string,int,real,date (если не указано то string)
	 * @param data
	 *            данные для выгрузки. Каждый элемент списка это отдельная
	 *            строка таблицы. Каждый элемент строки содержит данные ячейки.
	 *            Порядок данных совпадает порядком следования столбцов
	 * @throws OTExcelException
	 */
	@SuppressWarnings({"rawtypes"})
	public static void exportCommentsToExcel(List<Map<String, Object>> columnsMeta, List<List> data, String outFile) throws OTExcelException, ParseException {
		
		Thread.currentThread().setContextClassLoader(OTCommentsSheetGeneration.class.getClassLoader());
		
		final OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		final Sheet sheet = wb.createSheet("Comments");
		
		final Map<String, Object> headerStyleProps = new HashMap<>();
		headerStyleProps.put("background", IndexedColors.GREEN.name());
		final CellStyle headerStyle = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle("center"), headerStyleProps));
		
		final Map<String, Object> format = new HashMap<>();
		format.put("type", "date");
		format.put("template", "dd.MM.yyyy HH:mm");
		final Map<String, Object> rowDateStyleProps = new HashMap<>();
		rowDateStyleProps.put("format", format);
		
		final CellStyle rowDateStyle = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle("right"), rowDateStyleProps));
		final CellStyle rowStyle = wb.createCellStyle(SimpleStyle.getBorderAroundStyle());
		
		final int left = 0;// крайний левый столбец
		final int top = 0;// крайняя верхняя строка
		int rowNum = top;
		int colNum = left;
		
		final DictColumn[] columns = new DictColumn[columnsMeta.size()];
		for (Map<String, Object> col : columnsMeta) {
			columns[colNum - left] = new DictColumn(col);
			
			ExcelUtils.setCellValue(sheet, colNum, rowNum, (String) col.get(DISPLAY_NAME), headerStyle);
			colNum++;
		}
		
		for (List row : data) {
			colNum = left;
			rowNum++;
			for (Object col : row) {
				setCellValue(col, columns, colNum, rowNum, sheet, rowStyle, rowDateStyle);
				colNum++;
			}
		}
		
		for (int i = 0; i < colNum; i++) {
			sheet.autoSizeColumn(i);
		}
		
		sheet.setColumnWidth(3, 60 * 256); // на 60 символов
		
		wb.saveWorkbookToFile(outFile);
	}
	
	private static void setCellValue(Object col, DictColumn[] columns, int colNum, int rowNum, Sheet sheet, CellStyle rowStyle, CellStyle rowDateStyle) 
			throws ParseException {
		
		final SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd-HH-mm-ss");
		final int left = 0;// крайний левый столбец
		
		if (col != null) {
			final DictColumn colMeta = columns[colNum - left];
			switch (colMeta.getDataType()) {
				case DATE:
					ExcelUtils.setCellValue(sheet, colNum, rowNum, sdf.parse((String) col), rowDateStyle);
					break;
				case INT:
					if (col.getClass().isAssignableFrom(Double.class)) {
						ExcelUtils.setCellValue(sheet, colNum, rowNum, ((Double) col).intValue(), rowStyle);
					} else {
						ExcelUtils.setCellValue(sheet, colNum, rowNum, (int) col, rowStyle);
					}
					break;
				case STRING:
					ExcelUtils.setCellValue(sheet, colNum, rowNum, (String) col, rowStyle);
					break;
				case REAL:
					ExcelUtils.setCellValue(sheet, colNum, rowNum, (double) col, rowStyle);
					break;
			}
		} else {
			ExcelUtils.setCellValue(sheet, colNum, rowNum, "", rowStyle);
		}
	}
}

class DictColumn {
	
	private CellDataType dataType;
	private int width = 10;
	private String displayName;
	private String name;
	private static final String STRING = "string";
	private static final String INT = "int";
	private static final String REAL = "real";
	private static final String DATE = "date";
	private static final String WIDTH_SIZE = "width";
	private static final String DATA_TYPE = "data_type";
	private static final String DISPLAY_NAME = "display_name";
	private static final String NAME_STR = "name";
	
	public DictColumn(String dataType, String parName) {
		switch (dataType) {
			case STRING:
				this.dataType = CellDataType.STRING;
				break;
			case INT:
				this.dataType = CellDataType.INT;
				break;
			case REAL:
				this.dataType = CellDataType.REAL;
				break;
			case DATE:
				this.dataType = CellDataType.DATE;
				break;
			default:
				this.dataType = null;
				break;
			}
		name = parName;
	}

	public DictColumn(Map<String, Object> colMetadata) {
		displayName = (String) colMetadata.get(DISPLAY_NAME);
		name = (String) colMetadata.get(NAME_STR);
		if (colMetadata.get(WIDTH_SIZE) != null) {
			width = (int) colMetadata.get(WIDTH_SIZE);
		}
		if (colMetadata.get(DATA_TYPE) == null) {
			dataType = CellDataType.STRING;
		} else {
			if (colMetadata.get(DATA_TYPE).equals(STRING)) {
				dataType = CellDataType.STRING;
			} else if (colMetadata.get(DATA_TYPE).equals(INT)) {
				dataType = CellDataType.INT;
			} else if (colMetadata.get(DATA_TYPE).equals(REAL)) {
				dataType = CellDataType.REAL;
			} else if (colMetadata.get(DATA_TYPE).equals(DATE)) {
				dataType = CellDataType.DATE;
			}
		}
	}

	@SuppressWarnings({ "rawtypes", "unchecked" })
	public Map<String, Object> toMap() {
		final Map res = new HashMap();
		res.put(NAME_STR, name);
		res.put(DISPLAY_NAME, displayName);
		res.put(WIDTH_SIZE, width);
		switch (dataType) {
		case DATE:
			res.put(DATA_TYPE, DATE);
			break;
		case STRING:
			res.put(DATA_TYPE, STRING);
			break;
		case INT:
			res.put(DATA_TYPE, INT);
			break;
		case REAL:
			res.put(DATA_TYPE, REAL);
			break;
		}
		return res;
	}

	public CellDataType getDataType() {
		return dataType;
	}

	public int getWidth() {
		return width;
	}

	public String getDisplayName() {
		return displayName;
	}

	public String getName() {
		return name;
	}
}

enum CellDataType {
	DATE, INT, STRING, REAL
}
