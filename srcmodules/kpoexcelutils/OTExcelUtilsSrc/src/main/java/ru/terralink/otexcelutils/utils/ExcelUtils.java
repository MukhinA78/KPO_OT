package ru.terralink.otexcelutils.utils;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.util.Date;

import org.apache.poi.common.usermodel.HyperlinkType;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CreationHelper;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.Hyperlink;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.RichTextString;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFRichTextString;

/**
 * Created on 22.09.2009, 9:58:09
 *
 * @author sakovnichd
 */
public final class ExcelUtils {

	private ExcelUtils() {
	}


	public static byte[] getWorkbookBytes(Workbook wb) {

		final ByteArrayOutputStream fileOut = new ByteArrayOutputStream();
		try {
			wb.write(fileOut);
		} catch (IOException ex) {
			ex.printStackTrace();
		}

		return fileOut.toByteArray();
	}

	public static void writeWorkbook(Workbook wb, OutputStream os) {
		try {
			wb.write(os);
		} catch (IOException ex) {
			ex.printStackTrace();
		} finally {
			try {
				wb.close();
				os.close();
			} catch (IOException e) {
				throw new RuntimeException(e);
			}
		}
	}


	public static void setCellValue(Sheet sheet, int col, int row, String value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}

	public static void setCellValue(Sheet sheet, int col, int row, double value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}

	public static void setCellValue(Sheet sheet, int col, int row, int value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}

	/**
	 * Also you must apply a style that supports time formatting
	 */
	public static void setCellValue(Sheet sheet, int col, int row, Date value) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellValue(value);
	}


	public static void setCellValue(Sheet sheet, int col, int row, String value, CellStyle style) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellValue(value);
		cell.setCellStyle(style);
	}

	public static void setCellValue(Sheet sheet, int col, int row, double value, CellStyle style) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellValue(value);
		cell.setCellStyle(style);
	}

	public static void setCellValue(Sheet sheet, int col, int row, int value, CellStyle style) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellValue(value);
		cell.setCellStyle(style);
	}

	/**
	 * Style must support time formatting
	 */
	public static void setCellValue(Sheet sheet, int col, int row, Date value, CellStyle style) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellValue(value);
		cell.setCellStyle(style);
	}
	
	public static void setExcelCellValue(Sheet sheet, int col, int row, String value, CellStyle style) {
		
		setExcelCellValue(sheet, col, row, value, style);
	}

	public static void setExcelCellValue(Sheet sheet, int col, int row, double value, CellStyle style) {
		
		setExcelCellValue(sheet, col, row, value, style);
	}

	public static void setExcelCellValue(Sheet sheet, int col, int row, int value, CellStyle style) {
		
		setExcelCellValue(sheet, col, row, value, style);
	}

	public static void setExcelCellValue(Sheet sheet, int col, int row, Date value, CellStyle style) {
		
		setExcelCellValue(sheet, col, row, value, style);
	}

	public static void setCellHyperlink(Sheet sheet, int col, int row, String url) {
		final Workbook wb = sheet.getWorkbook();
		final CreationHelper createHelper = wb.getCreationHelper();
		final Hyperlink link = createHelper.createHyperlink(HyperlinkType.URL);
		link.setAddress(url);
		final CellStyle hlinkStyle = wb.createCellStyle();
		final Font hlinkFont = wb.createFont();
		hlinkFont.setUnderline(Font.U_SINGLE);
		hlinkFont.setColor(IndexedColors.BLUE.getIndex());
		hlinkStyle.setFont(hlinkFont);
		Cell cell = getCell(sheet, col, row);
		if (cell == null) {
			cell = getCellForInsert(sheet, col, row);
		}
		cell.setHyperlink(link);
		cell.setCellStyle(hlinkStyle);
	}

		
	public static CellStyle getCellStyle(Workbook wb, short idx) {
		return wb.getCellStyleAt(idx);
	}

	public static CellStyle getCellStyle(Sheet sheet, short idx) {
		return getCellStyle(sheet.getWorkbook(), idx);
	}

	public static CellStyle getCellStyle(Sheet sheet, int col, int row) {
		final Cell cell = getCellForInsert(sheet, col, row);
		return cell.getCellStyle();
	}

	public static void setCellStyle(Sheet sheet, int col, int row, CellStyle style) {
		final Cell cell = getCellForInsert(sheet, col, row);
		cell.setCellStyle(style);
	}


	private static Cell getCellForInsert(Sheet sheet, int col, int row) {
		Row r = sheet.getRow(row);
		if (r == null) {
			r = sheet.createRow(row);
		}
		return getCellForInsert(r, col);
		
	}
	public static Cell getCellForInsert(Row r, int col) {
		
		final Cell c = r.getCell(col);
		return c == null ? r.createCell(col) : c;
	}


	public static Cell getCell(Sheet sheet, int col, int row) {
		final Row r = sheet.getRow(row);
		return r == null ? null : r.getCell(col);
	}
	
	public static CellStyle getBorderarountStyle(Workbook wb) {
		final CellStyle style = wb.createCellStyle();
		style.setBorderBottom(BorderStyle.THIN);
		style.setBottomBorderColor(IndexedColors.BLACK.index);
		style.setBorderLeft(BorderStyle.THIN);
		style.setLeftBorderColor(IndexedColors.BLACK.index);
		style.setBorderRight(BorderStyle.THIN);
		style.setRightBorderColor(IndexedColors.BLACK.index);
		style.setBorderTop(BorderStyle.THIN);
		style.setTopBorderColor(IndexedColors.BLACK.index);
		style.setWrapText(true);
		return style;
	}

	public static CellStyle getBoldBorderarountStyle(Workbook wb, HorizontalAlignment align) {
		final CellStyle style = getBorderarountStyle(wb);
		final Font font = getBoldFont(wb);
		style.setFont(font);
		style.setAlignment(align);
		return style;
	}

	public static Font getBoldFont(Workbook wb) {
		final Font font = wb.createFont();
		font.setBold(true);
		return font;
	}

	public static CellStyle getBoldStyle(Workbook wb, HorizontalAlignment align, short size) {
		return getBoldStyle(wb, align, IndexedColors.WHITE, size);
	}

	public static CellStyle getBoldStyle(Workbook wb, HorizontalAlignment align, IndexedColors bgColor, short size) {
		final CellStyle style = wb.createCellStyle();
		final Font font = wb.createFont();
		if (size > 0) {
			font.setFontHeightInPoints(size);
		}
		
		style.setFont(font);
		style.setAlignment(align);
		style.setFont(font);
		style.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		style.setFillForegroundColor(bgColor.getIndex());
		
		return style;
	}

	public static void addBordersToStyle(CellStyle style) {
		style.setBorderBottom(BorderStyle.THIN);
		style.setBottomBorderColor(IndexedColors.BLACK.index);
		style.setBorderLeft(BorderStyle.THIN);
		style.setLeftBorderColor(IndexedColors.BLACK.index);
		style.setBorderRight(BorderStyle.THIN);
		style.setRightBorderColor(IndexedColors.BLACK.index);
		style.setBorderTop(BorderStyle.THIN);
		style.setTopBorderColor(IndexedColors.BLACK.index);
		style.setWrapText(false);
	}

	public static void setExcelCellValue(Row row, short col, String value, CellStyle style) {
		final RichTextString rts = new XSSFRichTextString(value);
		row.createCell(col).setCellValue(rts);
		row.getCell(col).setCellStyle(style);
	}

	public static void setExcelCellValue(Row row, short col, int value, CellStyle style) {
		row.createCell(col).setCellValue(value);
		row.getCell(col).setCellStyle(style);
	}

	public static void setExcelCellValue(Row row, short col, String value) {
		final RichTextString rts = new XSSFRichTextString(value);
		row.createCell(col).setCellValue(rts);
	}
	
	public static void setExcelCellValue(Row row, short col, int value) {
		row.createCell(col).setCellValue(value);
	}
	
	public static void setExcelCellValue(Row row, short col, double value) {
		row.createCell(col).setCellValue(value);
	}
	
	public static void setExcelCellValue(Sheet sheet, int col, int row, String value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}

	public static void setExcelCellValue(Sheet sheet, int col, int row, double value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}

	public static void setExcelCellValue(Sheet sheet, int col, int row, int value) {
		getCellForInsert(sheet, col, row).setCellValue(value);
	}
	public static Font cloneExcelFont(Workbook wb,Font font){
			final Font newFont=wb.createFont();
			newFont.setBold(font.getBold());
			newFont.setCharSet(font.getCharSet());
			newFont.setColor(font.getColor());
			newFont.setFontHeight(font.getFontHeight());
			newFont.setFontName(font.getFontName());
			newFont.setItalic(font.getItalic());
			newFont.setStrikeout(font.getStrikeout());
			newFont.setTypeOffset(font.getTypeOffset());
			newFont.setUnderline(font.getUnderline());
			return newFont;
	}
}
