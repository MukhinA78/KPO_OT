if (!javascripts) {

	var javascripts = [];
}

if (!isJSON) {
	var isJSON = function(str) {
		var ret;
		try {
			ret = JSON.parse(str);
			return true;
		} catch (e) {

			return false;
		}
	}
}

if (!includeJS) {
	
	var includeJS = function(path) {
		
		var i;
		for ( i = 0; i < javascripts.length; i++ ) {
			if ( path == javascripts[i] ) {
				return false;
			}
		}
		javascripts.push(path);
		$.ajax({
			url: path,
			dataType: "script",
			async: false
		});
	}
}

if (!includeCSS) {
	var includeCSS = function (css) {

		if( !( $("body").is("#css_dynamicalContent") ) ){
			
			$("body").append("<div id='css_dynamicalContent'></div>");
		}
		for (var i = 0; i < javascripts.length; i++) {
			if (css == javascripts[i]) {
				return false;
			}
		}
		javascripts.push(css);
		$("#css_dynamicalContent").append(css);
	}
}