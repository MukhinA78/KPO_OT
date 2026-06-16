
function verify(origNodeID){
blockScreen();
var signNodeID = $('input[name="signature"]:checked').val();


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

function unblockScreen() {
    $.unblockUI();
}
