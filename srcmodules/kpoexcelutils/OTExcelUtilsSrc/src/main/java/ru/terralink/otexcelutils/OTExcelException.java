package ru.terralink.otexcelutils;

/**
 *
 * @author sakovnichd
 */
@SuppressWarnings("serial")
public class OTExcelException extends Exception
{

	public OTExcelException()
	{
	}

	public OTExcelException(String message)
	{
		super(message);
	}

	public OTExcelException(String message, Throwable cause)
	{
		super(message, cause);
	}

	public OTExcelException(Throwable cause)
	{
		super(cause);
	}
}
