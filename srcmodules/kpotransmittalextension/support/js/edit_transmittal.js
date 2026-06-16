function doSubmitTrans( requestType ) {
	
	
	var theForm = window.document.EditForm;
	
	//TRANS-1618 Checking func values when view is attached to Header form
			
	if (window.document.EditForm.func[0] != undefined) {
		
		theForm.func[0].value= 'transmittal.EditTransmittal2';	
	}else {
		
		theForm.func.value= 'transmittal.EditTransmittal2';	
	}
	
	theForm.requestType.value = requestType;
	//theForm.submit()
	var i, formObject = {};
	for (i = 0; i<theForm.length; i++){
		formObject[theForm[i].name] = theForm[i].value;
	};
	//if (formObject.Submit != 'Package And Save'){
		
		doUsualAction(theForm, requestType);
		return true;
	//}
	
	console.log("First action ...");
	formObject['noClearCache'] = true;
	$.ajax({
		url: "/otcs/cs.exe",
		type: 'post',
		dataType: 'application/json',
		data: formObject,
		success: function (data) {
			
		}
	})
	.always(function() {
		setTimeout(function(){
			console.log("Before second action ...");
			doUsualAction(theForm, requestType);
			console.log("After second action ...");
		}, 1000);
	})
	$(".modal").show();
	
	
	return true;
}

function doUsualAction(theForm, requestType) {
	
	//TRANS-1618 Checking func values when view is attached to Header form
			
	if (window.document.EditForm.func[0] != undefined) {
		
		theForm.func[0].value= 'transmittal.EditTransmittal2';	
	}else {
		
		theForm.func.value= 'transmittal.EditTransmittal2';	
	}
	
	theForm.requestType.value = requestType;
	theForm.submit();
	$(".modal").show();
	
	return true;
}