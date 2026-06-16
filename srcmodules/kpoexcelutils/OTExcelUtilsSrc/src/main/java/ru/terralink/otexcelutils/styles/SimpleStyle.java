package ru.terralink.otexcelutils.styles;

import java.util.HashMap;
import java.util.Map;

import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.IndexedColors;

import ru.terralink.otexcelutils.utils.*;

public final class SimpleStyle {
	
	SimpleStyle(){}
	public static Map<String, Object> getBorderAroundStyle()
	{
		return getBorderAroundStyle("left");
	}

	public static Map<String, Object> getBorderAroundStyle(final String align) {
		
		final Map<String, Object> border = new HashMap<>();
		border.put("around", BorderStyle.THIN);
		border.put("color", IndexedColors.BLACK.name());
		final Map<String, Object> props = new HashMap<>();
		props.put("border", border);
		props.put("align", align);
		props.put("wrap", true);

		return props;
	}

	public static Map<String, Object> getBorderAroundBoldStyle()
	{
		return getBorderAroundBoldStyle("left");
	}

	public static Map<String, Object> getBorderAroundBoldStyle(String align) {
		
		final Map<String, Object> font = new HashMap<>();
		font.put("bold", true);
		final Map<String, Object> props = new HashMap<>();
		props.put("font", font);
		
		return ExcelStyleUtils.stylePropsMerge(getBorderAroundStyle(align), props);
	}
}
