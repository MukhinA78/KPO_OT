package ru.terralink.otexcelutils.utils;

import java.util.HashMap;
import java.util.Map;

import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.Workbook;

public final class ExcelStyleUtils {

	private ExcelStyleUtils() {
	}


	public static CellStyle createEmptyStyle(Workbook wb) {
		return wb.createCellStyle();
	}

	public static Font createEmptyFont(Workbook wb) {
		return wb.createFont();
	}

	public static Font cloneExcelFont(Workbook wb, Font font) {
		
		final Font newFont = wb.createFont();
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

	@SafeVarargs
	@SuppressWarnings("unchecked")
	public static Map<String, Object> stylePropsMerge(Map<String, Object>... maps) {
		
		if (maps.length == 0) {
			return new HashMap<>();
		} else if (maps.length == 1) {
			return maps[0];
		} else {
			final Map<String, Object> result = new HashMap<>();
			for (Map<String, Object> map : maps) {
				map.entrySet().forEach(entry -> result.put(entry.getKey(),
					result.get(entry.getKey()) instanceof Map && entry.getValue() instanceof Map
							? stylePropsMerge((Map<String, Object>) result.get(entry.getKey()),
									(Map<String, Object>) entry.getValue())
							: entry.getValue()));
			}
			return result;
		}
	}
}