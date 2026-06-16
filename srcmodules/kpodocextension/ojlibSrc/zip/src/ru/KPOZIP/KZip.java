package ru.KPOZIP;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;
import java.util.zip.ZipOutputStream;


public class KZip {
	
	public String sayMeow( int count ) {
		String ret = "";
		for ( int i = 0; i < count; i++ ) {
			ret += "Meow ";
		}
		return ret;
	}
	 public static boolean deleteDirectory(File file) throws IOException {
		// use listFiles() method for getting sub files
		 if ( !file.exists() ){
			throw new IOException( "Directory isn't exist." );
		}
		for (File subfile : file.listFiles()) {  
			// if the subfile is a folder, recursively call the deleteDirectory()method  
			if (subfile.isDirectory()) {	// isDirectory() method is used to check whether subfile is a folder or not  
				deleteDirectory(subfile);  
			}  
			// use delete() method for deleting file and empty folder  
			subfile.delete();  
		}
		return true;
	}
	@SuppressWarnings("unchecked")
	public Map<String, Object> DeletePath( String path ) {
		@SuppressWarnings("rawtypes")
		Map ret = new HashMap<>();
		try {
			File dir = new File(path);
			boolean success = deleteDirectory( dir );
			if (!success) {
				throw new IOException("Can't make directory" );
			}
			dir.delete();
			ret.put( "ok", true );
		} catch (IOException e) {
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		}
		return ret;
	}
	@SuppressWarnings("unchecked")
	public Map<String, Object> CreatePath( String path ) {
		@SuppressWarnings("rawtypes")
		Map ret = new HashMap<>();
		try {
			File theDir = new File( path );
			if (!theDir.exists()){
				boolean success = theDir.mkdirs();
				if (!success) {
					throw new IOException("Can't make directory" );
				}
			}
			ret.put( "ok", true );
		} catch (IOException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		}
		return ret;
	}
	@SuppressWarnings("unchecked")
	public Map<String, Object> UnZip( String sourcePath, String outputFileDirPath ) {
		@SuppressWarnings("rawtypes")
		Map ret = new HashMap<>();
		String fileZip = sourcePath;
		File destDir = new File( outputFileDirPath );
		try {
			byte[] buffer = new byte[1024];
			@SuppressWarnings("resource")
			ZipInputStream zis = new ZipInputStream(new FileInputStream(fileZip));
			ZipEntry zipEntry;
			zipEntry = zis.getNextEntry();
			while (zipEntry != null) {
				File newFile = newFile(destDir, zipEntry);
				if (zipEntry.isDirectory()) {
					if (!newFile.isDirectory() && !newFile.mkdirs()) {
						throw new IOException("Failed to create directory " + newFile);
					}
				} else {
					// fix for Windows-created archives
					File parent = newFile.getParentFile();
					if (!parent.isDirectory() && !parent.mkdirs()) {
						throw new IOException("Failed to create directory " + parent);
					}
					// write file content
					FileOutputStream fos = new FileOutputStream(newFile);
					int len;
					while ((len = zis.read(buffer)) > 0) {
						fos.write(buffer, 0, len);
					}
					fos.close();
				}
				zipEntry = zis.getNextEntry();
			}
			zis.closeEntry();
			zis.close();
			ret.put( "ok", true );
		} catch (IOException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		}
		
		return ret;
	}
	
	public Map<String, Object> ZipFolder( String sourcePath, String outputFilePath, boolean toRoot ) {
		
		if( toRoot ) {
			return ZipFolderToRoot( sourcePath, outputFilePath );
		} else {
			File dir = new File( sourcePath );
			File[] names = dir.listFiles();
			String[] content = {};
			for(File name : names)
			{	int n = content.length;
				content = Arrays.copyOf(content, n + 1);// a(name.getPath());
				content[ n ] = name.getPath();
			}
			return ZipFolderContent( content, outputFilePath );
		}
	}
	@SuppressWarnings("unchecked")
	public Map<String, Object> ZipFolderToRoot( String sourcePath, String outputFilePath ) {
		@SuppressWarnings("rawtypes")
		Map ret = new HashMap<>();
		
		String sourceFile = sourcePath;
		FileOutputStream fos;
		try {
			fos = new FileOutputStream( outputFilePath );
			ZipOutputStream zipOut = new ZipOutputStream(fos);
			
			File fileToZip = new File(sourceFile);
			zipFile(fileToZip, fileToZip.getName(), zipOut);
			
			zipOut.close();
			fos.close();
			ret.put( "ok", true );
		} catch (FileNotFoundException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		} catch (IOException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		}
		return ret;
	}
	@SuppressWarnings("unchecked")
	public Map<String, Object> ZipFolderContent( String[] sourcePaths, String outputFilePath ) {
		@SuppressWarnings("rawtypes")
		Map ret = new HashMap<>();
		
		//String sourceFile;// = sourcePath;
		FileOutputStream fos;
		try {
			fos = new FileOutputStream( outputFilePath );
			ZipOutputStream zipOut = new ZipOutputStream(fos);
			for( String sourceFile : sourcePaths ) {
				
				File fileToZip = new File(sourceFile);
				zipFile(fileToZip, fileToZip.getName(), zipOut);
			}
			zipOut.close();
			fos.close();
			ret.put( "ok", true );
		} catch (FileNotFoundException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		} catch (IOException e) {
			// TODO Auto-generated catch block
			ret.put( "ok", false );
			ret.put( "errMsg", e.toString() );
		}
		return ret;
	}
	private static File newFile(File destinationDir, ZipEntry zipEntry) throws IOException {
		File destFile = new File(destinationDir, zipEntry.getName());
		
		String destDirPath = destinationDir.getCanonicalPath();
		String destFilePath = destFile.getCanonicalPath();
		
		if (!destFilePath.startsWith(destDirPath + File.separator)) {
			throw new IOException("Entry is outside of the target dir: " + zipEntry.getName());
		}
		
		return destFile;
	}
	
	private static void zipFile( File fileToZip, String fileName, ZipOutputStream zipOut) throws IOException {
		
		if (fileToZip.isHidden()) {
			return;
		}
		if (fileToZip.isDirectory()) {
			if (fileName.endsWith("/")) {
				zipOut.putNextEntry(new ZipEntry(fileName));
				zipOut.closeEntry();
			} else {
				zipOut.putNextEntry(new ZipEntry(fileName + "/"));
				zipOut.closeEntry();
			}
			File[] children = fileToZip.listFiles();
			for (File childFile : children) {
				zipFile(childFile, fileName + "/" + childFile.getName(), zipOut);
			}
			return;
		}
		FileInputStream fis = new FileInputStream(fileToZip);
		ZipEntry zipEntry = new ZipEntry(fileName);
		zipOut.putNextEntry(zipEntry);
		byte[] bytes = new byte[1024];
		int length;
		while ((length = fis.read(bytes)) >= 0) {
			zipOut.write(bytes, 0, length);
		}
		fis.close();
	}
	
	public static void main( String args[] ) throws Exception {
		KZip r = new KZip();
		//Map ret = r.ZipFolder( "C:\\tmp\\pawdpatches_РУС", "C:\\tmp\\pawdpatches.zip" );
		//Map ret = r.UnZip("C:\\tmp\\pawdpatches.zip", "C:\\tmp\\1");
		//Map ret = r.CreatePath( "C:\\tmp\\TEST146\\TEST3\\TEST4\\TEST5\\TEST6" );
		//                         C:\OPENTEXT\temp\41cba8aa-ac89-43da-8a52-fc443cdb1fb4
		//Map ret = r.DeletePath("C:\\OPENTEXT\\temp\\f0c4cfec-d279-4fe8-a7c7-0f787d4daa32");
		String[] paths = { "C:\\temp\\TEST\\TEST1", "C:\\temp\\TEST\\TEST2" };
		//Map ret = r.ZipFolderContent( paths, "C:\\tmp\\pawdpatches.zip" );
		Map ret = r.ZipFolder( "C:\\temp\\TEST", "C:\\tmp\\pawdpatches.zip", false );
		System.out.println( r.sayMeow(15) );
	}
}
