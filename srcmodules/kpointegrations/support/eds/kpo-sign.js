//getSignedContent, getSignerInfos 

function signFile(selectedStorage, filePath, attachData) {
	if (filePath !== null && filePath !== "") {
		blockScreen();
		createCMSSignatureFromFile(selectedStorage, "SIGNATURE", filePath, attachData, "signCallback");
	} else {
		alert("Choose file to be signed!");
	}
}

function signBase64(selectedStorage, base64Content, attachData) {
	showSpinner();
	if (base64Content !== null && base64Content !== "") {
		blockScreen();
		createCMSSignatureFromBase64(selectedStorage, "SIGNATURE", base64Content, attachData, "signCallback");
	} else {
		alert("Nothing to sign!");
		hideSpinner();
	}
}

function signCallback(result) {
	unblockScreen();
	if (result['code'] === "500") {
		alert(result['message']);
	} else if (result['code'] === "200") {

		var res = result['responseObject'];
		$("#signature").val(res);
		$("#signature").show();

		
		// trigger server event to proceed with signature
		//$("#btnOK").click();
		SaveSignatured();
		//$("#btnOK").removeAttr("disabled");
		$("#SignButton").attr("disabled", true);
		hideSpinner();
	}
}

function showSpinner() {
	$('#signform').block({ 
		message: '<h1>Signing</h1>', 
		css: { border: '3px solid #a00' } 
	}); 
	$(".signspinner").show();
}

function hideSpinner() {
	$('#signform').unblock(); 
	$(".signspinner").hide();
}

function SaveSignatured(){
	
	$.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data: {
					"func"	:	"kpointegrations.SaveSignatured",
					"origNodeID":	g_vars.origNodeID,
					"parentID":	g_vars.parentID,
					"base64Data": $("#signature").val()
				},
				success: function(response, status, xhr){ 
					var ct = xhr.getResponseHeader("content-type") || "";
					if (ct.indexOf('html') > -1) {
						alert("Error dispatching request. You maybe need to log in...");
					}
					if (ct.indexOf('json') > -1) {
						$("#warning").hide();
						if(response.ok){
							$("#message").html( response.message );
							$("#result").show();
							$("#infoSigners").attr("src", response.infoSigners);
							$("#infoSigners").show();
							
						} else {
							$("#message").html( response.message );
							$("#result").show();
							$("#infoSigners").hide();
						}
					}
				},
				error: function (jqXHR, exception) {
					var msg = '';
					if (jqXHR.status === 0) {
						msg = 'Not connect.\n Verify Network.';
					} else if (jqXHR.status == 404) {
						msg = 'Requested page not found. [404]';
					} else if (jqXHR.status == 500) {
						msg = 'Internal Server Error [500].';
					} else if (exception === 'parsererror') {
						msg = 'Requested JSON parse failed.';
					} else if (exception === 'timeout') {
						msg = 'Time out error.';
					} else if (exception === 'abort') {
						msg = 'Ajax request aborted.';
					} else {
						msg = 'Uncaught Error.\n' + jqXHR.responseText;
					}
					
					alert("ERROR: " + msg);
				}
			} ); 
}

function verify(){

	var origNodeID = g_vars.origNodeID
	var signNodeID = g_vars.signNodeID
	
	if (signNodeID == 0) return;
	
	blockScreen();
		$.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data: {
					"func"	:	"kpointegrations.VerifySignature2",
					"origNodeID":	origNodeID,
					"signNodeID":	signNodeID
					
				},
				success: function(response, status, xhr){ 
					var ct = xhr.getResponseHeader("content-type") || "";
					if (ct.indexOf('html') > -1) {
						alert("Error dispatching request. You maybe need to log in...");
					}
					if (ct.indexOf('json') > -1) {
						if(response.ok){
							//$("#message").html( response.message );
							//$("#result").show();
							//$("#infoSigners").attr("src", response.infoSigners);
							//$("#infoSigners").show();
							
						} else {
							$("#message").html( response.message );
							$("#result").show();
							$("#SignButton").attr("disabled", true);
							//$("#infoSigners").hide();
						}
					}
					unblockScreen();
				},
				error: function (jqXHR, exception) {
					var msg = '';
					if (jqXHR.status === 0) {
						msg = 'Not connect.\n Verify Network.';
					} else if (jqXHR.status == 404) {
						msg = 'Requested page not found. [404]';
					} else if (jqXHR.status == 500) {
						msg = 'Internal Server Error [500].';
					} else if (exception === 'parsererror') {
						msg = 'Requested JSON parse failed.';
					} else if (exception === 'timeout') {
						msg = 'Time out error.';
					} else if (exception === 'abort') {
						msg = 'Ajax request aborted.';
					} else {
						msg = 'Uncaught Error.\n' + jqXHR.responseText;
					}
					
					alert("ERROR: " + msg);
					unblockScreen();
				}
			} ); 





}

function blockScreen() {
    $.blockUI({
        message: '<img src="'+ g_vars.img +'kpointegrations/img/loading.gif" /><br/>Подождите, выполняется проверка подписи ...',
        css: {
            border: 'none',
            padding: '15px',
            backgroundColor: '#000',
            '-webkit-border-radius': '10px',
            '-moz-border-radius': '10px',
            opacity: .5,
            color: '#fff'
        }
    });
}

function back() {
	window.location.href = g_vars.nextUrl;
};

$(document).ready( setTimeout(function () {
	getActiveTokensCall();
	verify();
}, 200));