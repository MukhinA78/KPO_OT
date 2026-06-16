import static org.junit.Assert.*;
import static ru.terralink.otexcelutils.OTCommentsSheetGeneration.*;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.text.ParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.junit.Test;

import ru.terralink.otexcelutils.*;

@SuppressWarnings({ "rawtypes", "unchecked" })
public class ExcelSG {


	@Test
	public void test()
			throws OTExcelException, IOException, FileNotFoundException, ParseException {

		List cols = new ArrayList();
		Map col;
		col = new HashMap();
		col.put("name", "Recipient");
		col.put("display_name", "Recipient");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "Document");
		col.put("display_name", "Document");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "ResponseDate");
		col.put("display_name", "Response Date");
		col.put("data_type", "date");
		col.put("width", 15);
		cols.add(col);
		col = new HashMap();
		col.put("name", "Response");
		col.put("display_name", "Response");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "Attachment");
		col.put("display_name", "Attachment");
		col.put("data_type", "string");
		cols.add(col);

		List data = new ArrayList();
		List row;
		row = new ArrayList();
		row.add("Tester 1 Tester 1 Tester 1");
		row.add("Document 1 Tester 1 Tester 1");
		row.add("2015-01-01-10-12-00");
		row.add("Response 1");
		row.add("Attachment 1");
		data.add(row);
		row = new ArrayList();
		row.add("Tester 2");
		row.add("Document 2");
		row.add("2015-01-02-10-12-00");
		row.add("Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response 2");
		row.add("Attachment 2");
		data.add(row);
		row = new ArrayList();
		row.add("Tester 3");
		row.add("Document 3");
		row.add("2015-01-03-10-12-00");
		row.add("Response 3");
		row.add("Attachment 3");
		data.add(row);

		exportCommentsToExcel(cols, data, "c:\\tests\\sg0.xlsx");
		assertTrue(new File("c:\\tests\\sg0.xlsx").exists());
	}

	@Test
	public void test2()
			throws OTExcelException, IOException, FileNotFoundException, ParseException {

		List cols = new ArrayList();
		Map col;
		col = new HashMap();
		col.put("name", "Recipient");
		col.put("display_name", "Recipient");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "Document");
		col.put("display_name", "Document");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "ResponseDate");
		col.put("display_name", "Response Date");
		col.put("data_type", "date");
		col.put("width", 15);
		cols.add(col);
		col = new HashMap();
		col.put("name", "Response");
		col.put("display_name", "Response");
		col.put("data_type", "string");
		cols.add(col);
		col = new HashMap();
		col.put("name", "Attachment");
		col.put("display_name", "Attachment");
		col.put("data_type", "string");
		cols.add(col);

		List data = new ArrayList();
		List row;
		row = new ArrayList();
		row.add("Tester 1 Tester 1 Tester 1");
		row.add("Document 1 Tester 1 Tester 1");
		row.add("2015-01-01-10-12-00");
		row.add("Response 1");
		row.add("Attachment 1");
		data.add(row);
		row = new ArrayList();
		row.add("Tester 2");
		row.add("Document 2");
		row.add("2015-01-02-10-12-00");
		row.add("Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response Response 2");
		row.add("Attachment 2");
		data.add(row);
		row = new ArrayList();
		row.add("Tester 3");
		row.add("Document 3");
		row.add("2015-01-03-10-12-00");
		row.add("Response 3");
		row.add("Attachment 3");
		data.add(row);

		exportCommentsToExcel(cols, data, "c:\\tests\\sg1.xlsx");
		assertTrue(new File("c:\\tests\\sg1.xlsx").exists());
	}

}
