package ru.kpopackage;

import com.itextpdf.text.pdf.PdfReader;
import com.itextpdf.text.pdf.parser.PdfTextExtractor;

import java.io.*;
import java.security.GeneralSecurityException;
import java.security.InvalidAlgorithmParameterException;
import java.security.KeyStore;
import java.security.KeyStoreException;
import java.security.cert.CertificateExpiredException;
import java.security.cert.CertificateNotYetValidException;
import java.security.cert.PKIXParameters;
import java.security.cert.X509Certificate;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.examples.signature.SigUtils;
import org.apache.pdfbox.io.IOUtils;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.encryption.SecurityProvider;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.COSFilterInputStream;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.PDSignature;
import org.bouncycastle.asn1.cms.Attribute;
import org.bouncycastle.asn1.cms.CMSAttributes;
import org.bouncycastle.asn1.cms.Time;
import org.bouncycastle.cert.X509CertificateHolder;
import org.bouncycastle.cert.jcajce.JcaX509CertificateConverter;
import org.bouncycastle.cms.CMSException;
import org.bouncycastle.cms.CMSProcessable;
import org.bouncycastle.cms.CMSProcessableByteArray;
import org.bouncycastle.cms.CMSSignedData;
import org.bouncycastle.cms.SignerInformation;
import org.bouncycastle.cms.SignerInformationVerifier;
import org.bouncycastle.cms.jcajce.JcaSimpleSignerInfoVerifierBuilder;
import org.bouncycastle.operator.OperatorCreationException;
import org.bouncycastle.util.Store;

	
public class PDFCheck {
	
	private static final String RESULT_ESF_TEMPLATE = "ESF-%s-%s-%s";
	private static final String ESF_REGEX = "ESF-(.+)-(.+)-(.+) ";
	private static final String MODIFIED = "Modified: ";
	private static final String ERRMSG = "errMsg";
	private static final String DATA = "data";
	private static final String OK = "ok";
	
	static Logger logger = Logger.getLogger("PDFCheck");
	
	public static String sayMeow(int count) {
		
		final StringBuilder bld = new StringBuilder(count);
		for (int i = 0; i < count; i++) {
			bld.append("Meow ");
		}
		return  bld.toString();
	}
	
	public static void main(String[] args) {
		
		try {
			final Map<String, Object> tstRes = getESFNumbers("C:\\Temp\\With_CS_ESF-111140007144-20260217-24638355.pdf");
			if (tstRes.get(OK).equals(true)) {
				
				final String msg = tstRes.toString();
				logger.info(msg);
			}
		} catch (IOException e) {
			e.printStackTrace();
		}
	}
	
	public static Map<String, Object> getESFNumbers(String filepath) throws IOException {
		
		String result = "";
		
		final Pattern pattern = Pattern.compile(ESF_REGEX);
		final Map<Integer, String> esfNumbers = new HashMap<>();
		final Map<String, Object> res = new HashMap<>();
		try {
			final PdfReader reader = new PdfReader(filepath);
			final int pages = reader.getNumberOfPages();
			String pageText = "";
			
			for (int i = 1; i <= pages; i++) {
				
				pageText = PdfTextExtractor.getTextFromPage(reader, i);
				final Matcher matcher = pattern.matcher(pageText);
				if (matcher.find()) {
					
					result = RESULT_ESF_TEMPLATE.formatted(matcher.group(1),matcher.group(2), matcher.group(3));
					final String[] parts = result.split(" ");
					esfNumbers.put(0, parts[0]);
				}
			}
			reader.close();
		} catch (IOException e) {
			
			res.put(OK, true);
			res.put(DATA, null);
			res.put(ERRMSG, e.getMessage());
		}
		
		if ("".equals(result)) {
			
			res.put(OK, false);
			res.put(DATA, null);
			res.put(ERRMSG, "ESF not finded.");
		} else {
			
			res.put(OK, true);
			res.put(DATA, esfNumbers);
		}
		return res;
	}
	
	public static Map<String, Object> getStampsInfo(String filepath) {
		
		return getStampsInfo(filepath, false);
	}
	
	public static Map<String, Object> getStampsInfo(String filepath, Boolean debugInfo) {
		
		final Map<String, Object> retVal = new HashMap<>();
		retVal.put(OK, true);
		retVal.put(ERRMSG, null);
		final List<Map<String, Object>> data = new ArrayList<>();
		retVal.put("data", data);
		if (Boolean.TRUE.equals(debugInfo)) {
			
			logger.info("Start...");
		}
		final File signedFile = new File(filepath);
		try (PDDocument document = Loader.loadPDF(signedFile)) {
			
			document.getSignatureDictionaries().forEach(sig -> {
				final Map<String, Object> verifyInfo = new HashMap<>();
				
				try (FileInputStream fis = new FileInputStream(signedFile);
					InputStream signedContentAsStream = new COSFilterInputStream(fis, sig.getByteRange())) {
					
					setVerifyInfo(verifyInfo, data, signedContentAsStream, sig, debugInfo);
				}catch (Exception e){
					e.printStackTrace();
					retVal.put(OK, false);
					retVal.put(ERRMSG, e.getMessage());
				}
			});
		} catch (Exception e) {
			e.printStackTrace();
			retVal.put(OK, false);
			retVal.put(ERRMSG, e.getMessage());
		}
		
		return retVal;
	}
	
	private static void setVerifyInfo(
			Map<String, Object> verifyInfo,
			List<Map<String, Object>> data,
			InputStream signedContentAsStream,
			PDSignature sig, Boolean debugInfo)
			throws OperatorCreationException, CMSException, GeneralSecurityException, IOException {
		
		final SimpleDateFormat sdf = new SimpleDateFormat("dd.MM.yyyy HH:mm:ss");
		final byte[] contents = sig.getContents();
		
		if (Boolean.TRUE.equals(debugInfo)) {
			
			logger.info("*** Signature found ***");
		}
		
		if (sig.getName() != null) {
			
			if (Boolean.TRUE.equals(debugInfo)) {
				
				logger.info("Name: " + sig.getName());
			}
			verifyInfo.put("Name", sig.getName());
		}
		
		if (sig.getSignDate() != null) {
			
			if (Boolean.TRUE.equals(debugInfo) && logger.isLoggable(Level.SEVERE)) {
				
				logger.info(MODIFIED + sdf.format(sig.getSignDate().getTime()));
			}
			
			verifyInfo.put("Modified", sdf.format(sig.getSignDate().getTime()));
		}
		
		final String subFilter = sig.getSubFilter();
		if (subFilter == null) {
			return;
		}
		
		if (Boolean.TRUE.equals(debugInfo)) {
			
			final String msg = "SubFilter: %s".formatted(subFilter);
			logger.info(msg);
		}
		verifyInfo.put("subFilter", subFilter);
		switch (subFilter) {
			
			case "adbe.pkcs7.detached", "ETSI.CAdES.detached" -> {
				verifyInfo.putAll(verifyPKCS7(signedContentAsStream, contents, sig, debugInfo));
				
				if (Boolean.TRUE.equals(debugInfo)) {
					
					final String msg = verifyInfo.toString();
					logger.info(msg);
				}
				data.add(verifyInfo);
			}
			default-> 
				throw new IllegalArgumentException("Incorrect filter type");
		}
	}
	
	/**
	 * Verify a PKCS7 signature.
	 *
	 * @param signedContentAsStream the byte sequence that has been signed
	 * @param contents the /Contents field as a COSString
	 * @param sig the PDF signature (the /V dictionary)
	 * @throws CMSException
	 * @throws OperatorCreationException
	 * @throws GeneralSecurityException
	 */
	private static Map<String, Object> verifyPKCS7(InputStream signedContentAsStream, byte[] contents, PDSignature sig, Boolean debugInfo)
			throws CMSException, OperatorCreationException, GeneralSecurityException, IOException {
		
		final Map<String, Object> retVal = new HashMap<>();
		retVal.put(OK, true);
		
		// inspiration:
		// http://stackoverflow.com/a/26702631/535646
		// http://stackoverflow.com/a/9261365/535646
		final CMSProcessable signedContent = new CMSProcessableByteArray(IOUtils.toByteArray(signedContentAsStream));
		CMSSignedData signedData;
		try {
			
			signedData = new CMSSignedData(signedContent, contents);
		} catch (CMSException ex) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "CMSSignedData: " + ex.getMessage() + ": " + ex.getCause().getMessage());
			return retVal;
		}
		
		final Store<X509CertificateHolder> certificatesStore = signedData.getCertificates();
		if (certificatesStore.getMatches(null).isEmpty()) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "No certificates in signature");
			return retVal;
		}
		
		final Collection<SignerInformation> signers = signedData.getSignerInfos().getSigners();
		if (signers.isEmpty()) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "No signers in signature");
			return retVal;
		}
		
		final SignerInformation signerInformation = signers.iterator().next();
		@SuppressWarnings("unchecked")
		Collection<X509CertificateHolder> matches =
				certificatesStore.getMatches(signerInformation.getSID());
		if (matches.isEmpty()) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "Signer '" + signerInformation.getSID().getIssuer() +
					", serial# " + signerInformation.getSID().getSerialNumber() +
					" does not match any certificates");
			return retVal;
		}
		final X509CertificateHolder certificateHolder = matches.iterator().next();
		final X509Certificate certFromSignedData = new JcaX509CertificateConverter().getCertificate(certificateHolder);
		if (Boolean.TRUE.equals(debugInfo) && logger.isLoggable(Level.SEVERE)) {
			
			logger.info( "certFromSignedData: %s".formatted(certFromSignedData));
		}

		SigUtils.checkCertificateUsage(certFromSignedData);
		
		
		retVal.put("Subject", certFromSignedData.getSubjectX500Principal().toString());
		if (certFromSignedData.getSubjectAlternativeNames() != null) {
			
			for (List<?> name : certFromSignedData.getSubjectAlternativeNames()) {
				
				if (name.get(0).equals(1)) {
					
					retVal.put("email", name.get(1));
				}
			}
		} else {
			
			retVal.put("email", null);
		}
		
		try {
			if (sig.getSignDate() != null) {
				
				certFromSignedData.checkValidity(sig.getSignDate().getTime());
				retVal.put(OK, true);
			} else {
				
				retVal.put(OK, false);
				retVal.put(ERRMSG, "Certificate cannot be verified without signing time");
			}
		} catch (CertificateExpiredException ex) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "Certificate expired at signing time");
		}
		catch (CertificateNotYetValidException ex) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, "Certificate not yet valid at signing time");
		}
		
		// usually not available
		if (signerInformation.getSignedAttributes() != null) {
			
			// From SignedMailValidator.getSignatureTime()
			final Attribute signingTime = signerInformation.getSignedAttributes().get(CMSAttributes.signingTime);
			if (signingTime != null) {
				
				final Time timeInstance = Time.getInstance(signingTime.getAttrValues().getObjectAt(0));
				try {
					certFromSignedData.checkValidity(timeInstance.getDate());
					retVal.put(OK, true);
				} catch (CertificateExpiredException ex) {
					
					retVal.put(OK, false);
					retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Certificate expired at signing time");
				} catch (CertificateNotYetValidException ex) {
					
					retVal.put(OK, false);
					retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Certificate not yet valid at signing time");
				}
			}
		}
		
		try {
			final SignerInformationVerifier siv = new JcaSimpleSignerInfoVerifierBuilder().
					setProvider(SecurityProvider.getProvider()).build(certFromSignedData);
			if (signerInformation.verify(siv)) {
				
				retVal.put(OK, true);
			} else {
				
				retVal.put(OK, false);
				retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Signature verification failed");
			}
		} catch (CMSException ex) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, ex.getMessage());
		}
		
		return retVal;
	}
	
	// for later use: get all root certificates. Will be used to check
	// whether we trust the root in the certificate chain.
	@SuppressWarnings("unused")
	private Set<X509Certificate> getRootCertificates()
			throws GeneralSecurityException, IOException {
		
		final Set<X509Certificate> rootCertificates = new HashSet<>();
		
		// https://stackoverflow.com/questions/3508050/
		final String filename = System.getProperty("java.home") + "/lib/security/cacerts";
		KeyStore keystore;
		try (FileInputStream is = new FileInputStream(filename)) {
			keystore = KeyStore.getInstance(KeyStore.getDefaultType());
			keystore.load(is, null);
		}
		
		PKIXParameters params = new PKIXParameters(keystore);
		params.getTrustAnchors().forEach(trustAnchor -> rootCertificates.add(trustAnchor.getTrustedCert()));
		
		// https://www.oracle.com/technetwork/articles/javase/security-137537.html
		try
		{
			keystore = KeyStore.getInstance("Windows-ROOT");
			keystore.load(null, null);
			params = new PKIXParameters(keystore);
			params.getTrustAnchors().forEach(trustAnchor -> rootCertificates.add(trustAnchor.getTrustedCert()));
		} catch (InvalidAlgorithmParameterException | KeyStoreException ex) {
			// empty or not windows
		}
		
		return rootCertificates;
	}
}
