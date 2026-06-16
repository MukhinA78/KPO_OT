import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertTrue;

import java.io.File;
import java.io.IOException;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

import org.apache.poi.ss.usermodel.CellStyle;
import org.junit.Test;

import ru.terralink.otexcelutils.*;
import ru.terralink.otexcelutils.styles.*;
import ru.terralink.otexcelutils.utils.*;

@SuppressWarnings("serial")
public class ExcelWB {

	@Test
	public void testSheetIndex() throws OTExcelException {
		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("1");
		assertNotNull(wb.getSheetIndex("1"));
		assertEquals(wb.getSheetIndex("1") + 1, 1);
		wb.createSheet("1 2");
		assertNotNull(wb.getSheetIndex("1 2"));
		assertEquals(wb.getSheetIndex("1 2") + 1, 2);
		wb.saveWorkbookToFile("c:\\tests\\wbSheetIndex.xlsx");
	}

	@Test
	public void testDate()
			throws OTExcelException, IOException {
		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");

		Map<String, Object> props = new HashMap<String, Object>() {
			{
				put("format", new HashMap<String, Object>() {
					{
						put("type", "date");
						put("template", "dd.MM.yyyy hh:mm");
					}
				});
			}
		};
		CellStyle style = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle("right"), props));

		wb.setCellValue(0, 1, 1, new Date());
		wb.setCellStyle(0, 1, 1, style);

		props = new HashMap<String, Object>() {
			{
				put("format", new HashMap<String, Object>() {
					{
						put("type", "date");
						put("template", "dd MMM yy");
					}
				});
			}
		};
		style = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle("right"), props));

		wb.setCellValue(0, 2, 1, new Date());
		wb.setCellStyle(0, 2, 1, style);

		wb.autoSizeColumn(0, 1);
		wb.saveWorkbookToFile("c:\\tests\\wbDate.xlsx");

		assertTrue(new File("c:\\tests\\wbDate.xlsx").exists());
	}

	@Test
	public void testFormat()
			throws OTExcelException, IOException {
		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");

		int row = 0;

		Map<String, Object> props = new HashMap<String, Object>() {
			{
				put("format", new HashMap<String, Object>() {
					{
						put("type", "date");
						put("template", "dd.MM.yyyy hh:mm");
					}
				});
			}
		};
		CellStyle style = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle("right"), props));

		wb.setCellValue(0, ++row, 1, new Date());
		wb.setCellStyle(0, row, 1, style);


		props = new HashMap<String, Object>() {
			{
				put("format", new HashMap<String, Object>() {
					{
						put("type", "number");
						put("template", "#,##0.00");
					}
				});
			}
		};
		style = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle(), props));

		wb.setCellValue(0, ++row, 1, 1.98957215);
		wb.setCellStyle(0, row, 1, style);

		props = new HashMap<String, Object>() {
			{
				put("format", new HashMap<String, Object>() {
					{
						put("type", "number");
						put("template", "_($* #,##0.00_);_($* (#,##0.00);_($* \"-\"??_);_(@_)");
					}
				});
			}
		};
		style = wb.createCellStyle(ExcelStyleUtils.stylePropsMerge(SimpleStyle.getBorderAroundStyle(), props));

		wb.setCellValue(0, ++row, 1, 1.98957215);
		wb.setCellStyle(0, row, 1, style);


		wb.autoSizeColumn(0, 1);
		wb.saveWorkbookToFile("c:\\tests\\wbFormat.xlsx");

		assertTrue(new File("c:\\tests\\wbFormat.xlsx").exists());
	}
}
