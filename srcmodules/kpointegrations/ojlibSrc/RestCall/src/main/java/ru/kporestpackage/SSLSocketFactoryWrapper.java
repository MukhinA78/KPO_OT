package ru.kporestpackage;

import java.io.IOException;
import java.net.InetAddress;
import java.net.Socket;
import java.net.UnknownHostException;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

public class SSLSocketFactoryWrapper extends SSLSocketFactory {
	private final SSLSocketFactory wrappedFactory;
	
	private final SSLParameters sslParameters;
	
	public SSLSocketFactoryWrapper(SSLSocketFactory factory, SSLParameters sslParameters) {
		this.wrappedFactory = factory;
		this.sslParameters = sslParameters;
	}
	
	public Socket createSocket(String host, int port) throws IOException, UnknownHostException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket(host, port);
		setParameters(socket);
		return socket;
	}
	
	public Socket createSocket(String host, int port, InetAddress localHost, int localPort) throws IOException, UnknownHostException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket(host, port, localHost, localPort);
		setParameters(socket);
		return socket;
	}
	
	public Socket createSocket(InetAddress host, int port) throws IOException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket(host, port);
		setParameters(socket);
		return socket;
	}
	
	public Socket createSocket(InetAddress address, int port, InetAddress localAddress, int localPort) throws IOException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket(address, port, localAddress, localPort);
		setParameters(socket);
		return socket;
	}
	
	public Socket createSocket() throws IOException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket();
		setParameters(socket);
		return socket;
	}
	
	public String[] getDefaultCipherSuites() {
		return this.wrappedFactory.getDefaultCipherSuites();
	}
	
	public String[] getSupportedCipherSuites() {
		return this.wrappedFactory.getSupportedCipherSuites();
	}
	
	public Socket createSocket(Socket s, String host, int port, boolean autoClose) throws IOException {
		SSLSocket socket = (SSLSocket)this.wrappedFactory.createSocket(s, host, port, autoClose);
		setParameters(socket);
		return socket;
	}
	
	private void setParameters(SSLSocket socket) {
		socket.setSSLParameters(this.sslParameters);
	}
}
