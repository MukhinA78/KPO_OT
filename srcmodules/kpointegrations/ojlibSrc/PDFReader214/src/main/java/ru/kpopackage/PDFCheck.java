package ru.kpopackage;

import java.io.*;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.pdfbox.examples.signature.SigUtils;
import org.apache.pdfbox.io.IOUtils;
import org.apache.pdfbox.pdmodel.encryption.SecurityProvider;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.COSFilterInputStream;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.PDSignature;
import org.bouncycastle.asn1.cms.Attribute;
import org.bouncycastle.asn1.cms.CMSAttributes;
import org.bouncycastle.asn1.cms.Time;

import org.bouncycastle.cert.X509CertificateHolder;
import org.bouncycastle.cert.jcajce.JcaX509CertificateConverter;
import org.bouncycastle.cms.*;
import org.bouncycastle.cms.jcajce.JcaSimpleSignerInfoVerifierBuilder;
import org.bouncycastle.operator.OperatorCreationException;
import org.bouncycastle.util.Store;
import java.security.*;
import java.security.cert.*;
import java.text.SimpleDateFormat;

	
public class PDFCheck {
	
	private static final String EMAIL_REGEX = "^[a-zA-Z0-9_+&*-]+(?:\\.[a-zA-Z0-9_+&*-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$";
	private static final String ESF_REGEX = "ESF-(.+)-(.+)-(.+) ";
	private static final String ERRMSG = "errMsg";
	private static final String DATA = "data";
	private static final String EMAIL = "email";
	private static final String OK = "ok";
	
	static Logger logger = Logger.getLogger("PDFCheck");
	
	public static String sayMeow2(int count) {
		
		final StringBuilder bld = new StringBuilder(count);
		for (int i = 0; i < count; i++) {
			
			bld.append("Meow ");
		}
		return  bld.toString();
	}
	
	public static void main(String[] args) {
		
		String msg;
		try {
			final Map<String, Object> result = getStampsInfo("C:\\Temp\\brava_configure_parameters.pdf", true);
			if (result.get(OK).equals(true)) {
				
				msg = result.toString();
				logger.info(msg);
			}
			final Map<String, Object> tstRes = getESFNumbers("C:\\Temp\\With_CS_ESF-111140007144-20260217-24638355.pdf");
			if (tstRes.get(OK).equals(true)) {
				
				msg = tstRes.toString();
				logger.info(msg);
			}
		} catch (IOException e) {
			e.printStackTrace();
		}
	}
	
	public static boolean isValidEmail(String email) {
		if (email == null) {
			return false;
		}
		// Compile the regex pattern
		final Pattern pattern = Pattern.compile(EMAIL_REGEX);
		// Create a matcher object
		Matcher matcher = pattern.matcher(email);
		// Return true if the email matches the pattern
		return matcher.matches();
	}
	
	public static Map<String, Object> getStampsInfo(String filepath){
		return getStampsInfo(filepath, false);
	}
	
	public static byte[] fileToBytes(File file) throws IOException {
		try (FileInputStream fis = new FileInputStream(file);
				ByteArrayOutputStream bos = new ByteArrayOutputStream();) {
			
			final byte[] buffer = new byte[4096]; // Read in chunks of 4KB
			int read;
			
			while ((read = fis.read(buffer)) != -1) {
				
				bos.write(buffer, 0, read);
			}
			return bos.toByteArray();
		}
	}
	
	private static void getInfo(PDSignature sig, Boolean debugInfo, File signedFile, Map<String, Object> retVal) {
		
		String msg;
		final SimpleDateFormat sdf = new SimpleDateFormat("dd.MM.yyyy HH:mm:ss");
		@SuppressWarnings("unchecked")
		final List<Map<String, Object>> data = (List<Map<String, Object>>) retVal.get(DATA);
		final Map<String, Object> verifyInfo = new HashMap<> ();
		try (FileInputStream fis = new FileInputStream(signedFile);
				InputStream signedContentAsStream = new COSFilterInputStream(fis, sig.getByteRange())) {
			final byte[] contents = sig.getContents(fileToBytes(signedFile));
			if (Boolean.TRUE.equals(debugInfo)) {
				
				logger.info("*** Signature found ***");
			}
			
			if (sig.getName() != null) {
				
				if (Boolean.TRUE.equals(debugInfo)) {
					
					msg = String.format("Name: %s", sig.getName());
					logger.info(msg);
				}
				verifyInfo.put("Name", sig.getName());
			}
			if (sig.getSignDate() != null) {
				
				if (Boolean.TRUE.equals(debugInfo)) {
					
					msg = String.format("Modified: %s", sdf.format(sig.getSignDate().getTime()));
					logger.info(msg);
				}
				
				verifyInfo.put("Modified", sdf.format(sig.getSignDate().getTime()));
			}
			final String subFilter = sig.getSubFilter();
			if (subFilter != null) {
				
				verifyInfo.put("subFilter", subFilter);
				switch (subFilter) {
				
					case "adbe.pkcs7.detached":
					case "ETSI.CAdES.detached":
						verifyInfo.putAll(verifyPKCS7(signedContentAsStream, contents, sig, debugInfo));
						data.add(verifyInfo);
						break;
					default: break;
				}
			}
		}catch (Exception e) {
			
			e.printStackTrace();
			retVal.put(OK, false);
			retVal.put(ERRMSG, e.getMessage());
		}
	}
	
	public static Map<String, Object> getStampsInfo(String filepath, Boolean debugInfo){
		
		final Map<String, Object> retVal = new HashMap <>();
		retVal.put(OK, true);
		retVal.put(ERRMSG, "");
		final List<Map<String, Object>> data = new ArrayList<>();
		retVal.put(DATA, data);
		
		final File signedFile = new File(filepath);
		try (PDDocument document = PDDocument.load(signedFile)) {
			
			document.getSignatureDictionaries().forEach(sig ->
				getInfo(sig, debugInfo, signedFile, retVal));
		} catch (Exception e) {
			
			e.printStackTrace();
			retVal.put(OK, false);
			retVal.put(ERRMSG, e.getMessage());
		}
		
		return retVal;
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
		
		@SuppressWarnings("unchecked")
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
		
		SignerInformation signerInformation = signers.iterator().next();
		@SuppressWarnings("unchecked")
		final Collection<X509CertificateHolder> matches =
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
		
		final String sb = certFromSignedData.getSubjectX500Principal().toString();
		retVal.put("Subject", sb);
		
		/** logger.info(certFromSignedData.getSubjectAlternativeNames()); */
		if (certFromSignedData.getSubjectAlternativeNames() != null) {
			
			for (List<?> name : certFromSignedData.getSubjectAlternativeNames()) {
				
				name.stream().filter((Object ni) -> isValidEmail(ni.toString())).forEach((Object ni) -> retVal.put(EMAIL, ni.toString()));
			}

		} else {
			final String subjectStr = (String)retVal.get("Subject");
			final String[] parts = subjectStr.split(",");
			retVal.put(EMAIL, "");
			for (String part : parts) {
				
				part = part.trim();
				final String[] parts2 = part.split("=");
				if(parts2.length == 2 && "EMAILADDRESS".equals(parts2[0])) {
					
					retVal.put(EMAIL, parts2[1]);
				}
			}
		}

		/**
		// Embedded timestamp
		TimeStampToken timeStampToken = SigUtils.extractTimeStampTokenFromSignerInformation(signerInformation);
		if (timeStampToken != null) {
			// tested with QV_RCA1_RCA3_CPCPS_V4_11.pdf
			// https://www.quovadisglobal.com/~/media/Files/Repository/QV_RCA1_RCA3_CPCPS_V4_11.ashx
			// also 021496.pdf and 036351.pdf from digitalcorpora
			SigUtils.validateTimestampToken(timeStampToken);
			X509Certificate certFromTimeStamp = SigUtils.getCertificateFromTimeStampToken(timeStampToken);
			// merge both stores using a set to remove duplicates
			HashSet<X509CertificateHolder> certificateHolderSet = new HashSet<>();
			certificateHolderSet.addAll(certificatesStore.getMatches(null));
			certificateHolderSet.addAll(timeStampToken.getCertificates().getMatches(null));
			SigUtils.verifyCertificateChain(new CollectionStore<>(certificateHolderSet),
					certFromTimeStamp,
					timeStampToken.getTimeStampInfo().getGenTime());
			SigUtils.checkTimeStampCertificateUsage(certFromTimeStamp);
			
			// compare the hash of the signature with the hash in the timestamp
			byte[] tsMessageImprintDigest = timeStampToken.getTimeStampInfo().getMessageImprintDigest();
			String hashAlgorithm = timeStampToken.getTimeStampInfo().getMessageImprintAlgOID().getId();
			byte[] sigMessageImprintDigest = MessageDigest.getInstance(hashAlgorithm).digest(signerInformation.getSignature());
			if (Arrays.equals(tsMessageImprintDigest, sigMessageImprintDigest)) {
				logger.info("timestamp signature verified");
			} else {
				logger.info("timestamp signature verification failed");
			}
		}
		*/
		try {
			if (sig.getSignDate() != null)
			{
				certFromSignedData.checkValidity(sig.getSignDate().getTime());
				/**logger.info("Certificate valid at signing time");*/
				retVal.put(OK, true);
			} else {
				/**logger.info("Certificate cannot be verified without signing time");*/
				retVal.put(OK, false);
				retVal.put(ERRMSG, "Certificate cannot be verified without signing time");
			}
		} catch (CertificateExpiredException ex) {
			/**logger.info("Certificate expired at signing time");*/
			retVal.put(OK, false);
			retVal.put(ERRMSG, "Certificate expired at signing time");
		}
		catch (CertificateNotYetValidException ex) {
			/**logger.info("Certificate not yet valid at signing time");*/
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
					/**logger.info("Certificate valid at signing time: " + timeInstance.getDate());*/
					retVal.put(OK, true);
				} catch (CertificateExpiredException ex) {
					
					/**logger.info("Certificate expired at signing time");*/
					retVal.put(OK, false);
					retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Certificate expired at signing time");
				} catch (CertificateNotYetValidException ex) {
					/**logger.info("Certificate not yet valid at signing time");*/
					retVal.put(OK, false);
					retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Certificate not yet valid at signing time");
				}
			}
		}
		/**logger.info(SecurityProvider.getProvider());*/
		
		try {
			final SignerInformationVerifier siv = new JcaSimpleSignerInfoVerifierBuilder().
					setProvider(SecurityProvider.getProvider()).build(certFromSignedData);
			if (signerInformation.verify(siv)) {
				/**logger.info("Signature verified");*/
				retVal.put(OK, true);
			} else {
				/**logger.info("Signature verification failed");*/
				retVal.put(OK, false);
				retVal.put(ERRMSG, retVal.get(ERRMSG) + " : Signature verification failed");
			}
		} catch (CMSException ex) {
			
			retVal.put(OK, false);
			retVal.put(ERRMSG, ex.getMessage());
		}
		/**
		if (CertificateVerifier.isSelfSigned(certFromSignedData)) {
		
			logger.info("Certificate is self-signed, LOL!");
		} else {
			logger.info("Certificate is not self-signed");
			
			if (sig.getSignDate() != null) {
			
				SigUtils.verifyCertificateChain(certificatesStore, certFromSignedData, sig.getSignDate().getTime());
			} else {
			
				logger.info("Certificate cannot be verified without signing time");
			}
		}
		*/
		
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
		params.getTrustAnchors().forEach(trustAnchor -> 
			rootCertificates.add(trustAnchor.getTrustedCert()));

		// https://www.oracle.com/technetwork/articles/javase/security-137537.html
		try {
			keystore = KeyStore.getInstance("Windows-ROOT");
			keystore.load(null, null);
			params = new PKIXParameters(keystore);
			params.getTrustAnchors().forEach(trustAnchor -> 
				rootCertificates.add(trustAnchor.getTrustedCert()));
		} catch (InvalidAlgorithmParameterException | KeyStoreException ex) {
			// empty or not windows
		}
		
		return rootCertificates;
	}
	
	public static Map<String, Object> getESFNumbers(String filepath) throws IOException {
		
		String result = "";
		
		final Pattern pattern = Pattern.compile(ESF_REGEX);
		final Map<Integer, String> esfNumbers = new HashMap<>();
		final Map<String, Object> res = new HashMap<>();
		try {
			final File file = new File(filepath);
			final PDDocument document = PDDocument.load(file);
			final PDFTextStripper stripper = new PDFTextStripper();
			final String text = stripper.getText(document);
			final Matcher matcher = pattern.matcher(text);
			if (matcher.find()) {
				
				
				final StringBuilder sb = new StringBuilder();
				sb.append("ESF-");sb.append(matcher.group(1));
				sb.append("-");sb.append(matcher.group(2));
				sb.append("-");sb.append(matcher.group(3));
				
				result = sb.toString();
				final String[] parts = result.split(" ");
				esfNumbers.put(0, parts[0]);
			}
			document.close();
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
}
