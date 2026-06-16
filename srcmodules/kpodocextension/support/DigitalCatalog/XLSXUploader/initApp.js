( function( $ ) {
	
	$.fn.sizeChanged = function (handleFunction) {
		var element = this;
		var lastWidth = element.width();
		var lastHeight = element.height();
		
		setInterval(function () {
			if (lastWidth === element.width()&&lastHeight === element.height() ) {
				return;
			}
			if (typeof (handleFunction) == 'function') {
				handleFunction(
					{ width: lastWidth, height: lastHeight },
					{ width: element.width(), height: element.height() },
					element
				);
				lastWidth = element.width();
				lastHeight = element.height();
			}
		}, 100 );
		return element;
	};

}( $ ) );

var app = angular.module('fileUploaderApp', ['MavAngularDirectives', 'Directives', 'DirectivesAttributes', 'DirectivesAttributes2', 'DirectivesAttributes3', 'DirectivesAttributesExt', 'EditDDMDocument', 'DDMInfo', 'DDMWF', 'ngSanitize'] );