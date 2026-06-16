function DispositionClick(serviceURL, disposition, NextURL) {
	$.ajax({
		type: "POST",
		async: false,
		url: serviceURL,
		dataType: "json",
		data: {disposition: disposition},
		success: function (data) {
			if (data.result == true) {
				SubmitMyPage(NextURL);
			} else {
				alert(data.message);
			}
		},
		error: function (xhr, ajaxOptions, thrownError) {
			alert(xhr.responseText + ' ' + thrownError);
		}
	});
}