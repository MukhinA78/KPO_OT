package ru.terralink.otexcelutils;

import java.io.FileInputStream;
import java.io.IOException;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.apache.poi.openxml4j.util.ZipSecureFile;

import ru.terralink.otexcelutils.utils.*;

/**
 *
 * @author sakovnichd
 */
public class OTExcelManager {
	
	OTExcelManager() {
		
	}
	
	@SuppressWarnings({ "rawtypes", "unchecked" })
	public static Map parseTableExcel(String filePath) throws IOException {
		
		ZipSecureFile.setMinInflateRatio(0.005d);
		
		final DecimalFormat df = new DecimalFormat("#0.#");
		try (Workbook wb = new XSSFWorkbook(new FileInputStream(filePath))) {
			final Sheet sheet = wb.getSheetAt(0);
			Cell cell;
	
			final int rowCount = 100;
			int colCount = 0;
			final int colLeft = 0;
			final int rowTop = 0;//Номер строки с заголовком (считается что он в первой строке)
			cell = ExcelUtils.getCell(sheet, colCount + colLeft, rowTop);
			final List<String> cols;
			cols = new ArrayList<>(10);
			while (cell != null) {
				final String name = cell.getStringCellValue();
				cols.add(name);
				colCount++;
				cell = ExcelUtils.getCell(sheet, colCount + colLeft, rowTop);
				if(cell==null) {
					cell = ExcelUtils.getCell(sheet, colCount + colLeft, rowTop+1);
				}
			}
			final int left = 0;// крайний левый столбец
			final int top = 0;// крайняя верхняя строка с данными
			int c;
			int r;
	
			final List<List> data = new ArrayList(rowCount);
			final List<Map<String, Object>> errors = new ArrayList<>();
	
			Cell detectRowCel1;
			Cell detectRowCel2;
			r = 0;
			detectRowCel1 = ExcelUtils.getCell(sheet, left, r + top);
			detectRowCel2 = ExcelUtils.getCell(sheet, left + 1, r + top);
	
			while (detectRowCel1 != null || detectRowCel2 != null) {
				final List rowData = new ArrayList(cols.size());
				for (c = 0; c < cols.size(); c++) {
					cell = ExcelUtils.getCell(sheet, c + left, r + top);
					if (cell == null) {
						rowData.add(null);
					} else {
						switch (cell.getCellType()) {
						case STRING:
						case FORMULA:
							rowData.add(cell.getStringCellValue());
							break;
						case NUMERIC:
							rowData.add(df.format(cell.getNumericCellValue()));
							break;
						case BOOLEAN:
							rowData.add(cell.getBooleanCellValue() + "");
							break;
						default:
							rowData.add(null);
						}
					}
				}
				data.add(rowData);
				r++;
				detectRowCel1 = ExcelUtils.getCell(sheet, left, r + top);
				detectRowCel2 = ExcelUtils.getCell(sheet, left + 1, r + top);
			}
	
			final Map res = new HashMap();
			res.put("data", data);
			res.put("leftDataCol", left);
			res.put("topDataRow", top);
			res.put("errors", errors);
			return res;
		}
	}
}
