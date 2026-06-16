function GetOTCSTicket(){
	
	return Promise.resolve( $.ajax( {
			url: gvars.url + "/api/v1/auth",
			type: "POST",
			contentType: "application/x-www-form-urlencoded",
			data:{ username: "WF-BATCH", password:"SAPSync162#"},
	} ) )
	.then( function( res ) {
		console.log( res )
	} )
	.catch(function(err) {
		console.log('Error: ',err.message );
	});
};
function getVar(name){
	if(name=(new RegExp('[?&]'+encodeURIComponent(name)+'=([^&]*)')).exec(location.search))
	return decodeURIComponent(name[1]);
}
function arrayBufferToBase64( buffer ) {
	var binary = '';
	var bytes = new Uint8Array( buffer );
	var len = bytes.byteLength;
	for (var i = 0; i < len; i++) {
		binary += String.fromCharCode( bytes[ i ] );
	}
	return window.btoa( binary );
}
function getBuffer(resolve) {
	var reader = new FileReader();
	reader.readAsArrayBuffer(fileData);
	reader.onload = function() {
		var arrayBuffer = reader.result;
		var bytes = new Uint8Array(arrayBuffer);
		resolve(bytes);
	}
};
function base64ToArrayBuffer(base64) {
	var binaryString = atob(base64);
	var bytes = new Uint8Array(binaryString.length);
	for (var i = 0; i < binaryString.length; i++) {
		bytes[i] = binaryString.charCodeAt(i);
	}
	return bytes.buffer;
};
function AddSignatureInfo(){
	var fileEl =document.getElementById( "uploadedFile" );
	
	var files = fileEl.files;
	fileData = new Blob([files[0]]);
	var promise = new Promise(getBuffer);
	promise.then( function( data ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url + "/api/v2/fin/UploadTravelDocument/0049011/0000015548/3",
			data:{
				fileContent: arrayBufferToBase64(data),
				fileName: "test-cover_sheet-000001.pdf",
				fileType: "application/pdf",
				userAcc: "MukhiAl"
			},
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
		} ) )
		.then( function( res ) {
			console.log( res )
		} )
	}).catch(function(err) {
		console.log('Error: ',err.message );
	});
	
};
/*
function AddSignatureInfo(){
	var fileEl =document.getElementById( "uploadedFile" );
	
	var files = fileEl.files;
	fileData = new Blob([files[0]]);
	var promise = new Promise(getBuffer);
	promise.then( function( data ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url + "/api/v2/fin/SetInvoiceFI/9665443/6800000040/2024",//1700000022
			data:{
				userAcc: "MukhiAl"
			},
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
		} ) )
		.then( function( data ) {
			console.log( "", data );
			return true;
		} )
	}).catch(function(err) {
		console.log('Error: ',err.responseJSON.error );
	});
	
};
*/
/*
function AddSignatureInfo(){
	var fileEl =document.getElementById( "uploadedFile" );
	
	var files = fileEl.files;
	fileData = new Blob([files[0]]);
	var promise = new Promise(getBuffer);
	promise.then( function( data ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			//contentType: "application/x-www-form-urlencoded",
			//contentType: 'application/json',
			url: gvars.url + "/api/v2/fin/DownloadDocument/9568076",
			data:{
				userAcc: "MukhiAl"
			},
			xhrFields:{
				responseType: 'blob'
			},
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
		} ) )
		.then( function( data ) {
			//data = new Uint8Array( data );
			const type = 'application/zip';
			const blob = new Blob([data], { type } );
			const a = document.createElement('a');
			a.style = 'display: none';
			document.body.appendChild(a);
			let url = URL.createObjectURL(blob);
			a.href = url;
			a.download = "xxx.zip";
			a.click();
			return true;
			//console.log( res )
		} )
	}).catch(function(err) {
		console.log('Error: ',err.message );
	});
	
};
*/
function GetSignatureInfo(){
	return Promise.resolve( $.ajax( {
		type: "POST",
		url: gvars.url + "/api/v2/kposigning/GetSignatureInfo/" + getVar( 'nodeID' ),
		headers: {
			OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
		}
	} ) )
	.then( function( res ) {
		console.log( res )
	} )
	.catch(function(err) {
		console.log('Error: ',err.responseJSON.error );
	});
}
console.log( getVar( 'guid' ) );
console.log( getVar( 'nodeID' ) );