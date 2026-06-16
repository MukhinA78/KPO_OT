import static org.junit.Assert.assertTrue;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.text.ParseException;

import org.junit.FixMethodOrder;
import org.junit.Test;
import org.junit.runners.MethodSorters;

import ru.terralink.otexcelutils.*;

@FixMethodOrder(MethodSorters.NAME_ASCENDING)
public class ExcelM {

	// @Ignore("not ready yet")
	@Test
	public void test0CreateMaxWorkbook() throws OTExcelException, ParseException, IOException, FileNotFoundException {

		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");

		// https://support.office.com/en-us/article/Excel-specifications-and-limits-1672b34d-7043-467e-8e27-269d656771c3#ID0EBABAAA=Excel_2010
		test(wb, 1040 * 1000);

		wb.saveWorkbookToFile("c:\\tests\\m.xlsx");
		assertTrue(new File("c:\\tests\\m.xlsx").exists());
	}

	@Test
	public void testCreateWorkbook() throws OTExcelException, ParseException, IOException, FileNotFoundException {

		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");

		test(wb, 100 * 1000);

		wb.saveWorkbookToFile("c:\\tests\\m1.xlsx");
		assertTrue(new File("c:\\tests\\m1.xlsx").exists());
	}

	@Test
	public void testEditWorkbook() throws OTExcelException, ParseException, IOException, FileNotFoundException {

		OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");

		wb.saveWorkbookToFile("c:\\tests\\m2.xlsx");
		assertTrue(new File("c:\\tests\\m2.xlsx").exists());

		wb.openFile("c:\\tests\\m2.xlsx");
		assertTrue(new File("c:\\tests\\m2.xlsx").delete());

		test(wb, 100 * 1000);

		wb.saveWorkbookToFile("c:\\tests\\m2.xlsx");
		assertTrue(new File("c:\\tests\\m2.xlsx").exists());
	}

	private void test(OTExcelWorkbook wb, int nums) throws OTExcelException, ParseException {
		for (int i = 0; i < nums; i++)
		{
			wb.setCellValue(0, i, 1, "qwe1");
			wb.setCellValue(0, i, 2, "qwe2");
			wb.setCellValue(0, i, 3, "qwe3");
			wb.setCellValue(0, i, 4, "qwe4");
			wb.setCellValue(0, i, 5, "qwe5");

			// wb.setCellHyperlink(row, 4, "http://ya.ru","ya.ru1");

			/* wb.setCellHyperlink(0, i, 3, "ya.ru","ya.ru2"); */
			if (i % 10000 == 0) {
				System.out.println(i);
			}
		}
		wb.autoSizeColumn(0, 1);
	}
}
