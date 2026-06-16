/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package ru.terralink.otexcelutils;

import static org.junit.Assert.assertTrue;

import java.awt.Color;
import java.io.IOException;

import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.xssf.usermodel.DefaultIndexedColorMap;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFColor;
import org.junit.After;
import org.junit.AfterClass;
import org.junit.Before;
import org.junit.BeforeClass;
import org.junit.Test;
import ru.terralink.otexcelutils.utils.ExcelStyleUtils;

/**
 *
 * @author xecmadmin
 */
public class OTExcelWorkbookTest {
	
	public OTExcelWorkbookTest() {
		//** */
	}
	
	@BeforeClass
	public static void setUpClass() {
		//** */
	}
	
	@AfterClass
	public static void tearDownClass() {
		//** */
	}
	
	@Before
	public void setUp() {
		//** */
	}
	
	@After
	public void tearDown() {
		//** */
	}

	/**
	 * Test of openFile method, of class OTExcelWorkbook.
	 */
	@Test
	public void testColors() throws OTExcelException{
		final OTExcelWorkbook wb = new OTExcelWorkbook();
		wb.createWorkbook();
		wb.createSheet("main");
		
		final int n = new XSSFColor(Color.decode("#FF00FF"), new DefaultIndexedColorMap()).getIndexed();
		final Color c1=Color.decode("#cccccc");
		System.out.println(c1);
		final XSSFColor c=new XSSFColor(c1, new DefaultIndexedColorMap());
		
		final XSSFCellStyle style = (XSSFCellStyle) ExcelStyleUtils.createEmptyStyle(wb.wb);
		
		style.setFillForegroundColor(c);
		style.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		System.out.println(n);
		wb.setCellValue(0, 1, 1, "qwe1");
		wb.setCellStyle(0, 1, 0, style);
		wb.mergeCells(0, 1, 1, 1, 3);
		wb.saveWorkbookToFile("D:\\xlstest.xlsx");
		assertTrue(true);
	}

	@Test
	public void testParce() throws IOException {
		OTExcelManager.parseTableExcel("C:\\Users\\hiloo\\OneDrive\\Рабочий стол\\MostWanted\\Projects\\KPO\\DDM project\\MDR Example.xlsx");
	}

	
}
