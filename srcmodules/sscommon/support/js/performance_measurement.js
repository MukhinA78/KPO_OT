var SSPerformanceMeas = (function() {

	var SSPerformanceMeas = function() {
			this.performance_data = {};
			this.performance('JS_all');
		}
	//	prototype
	SSPerformanceMeas.prototype = {
		constructor: SSPerformanceMeas,
		performance: function(q) {
			this.performance_data[q] = (this.performance_data[q] === undefined) ? new Date() : (new Date() - this.performance_data[q]) / 1000;
		},
		performance_to_string: function() {
			var qstr = '';
			var allstr = '';
			for (var i in this.performance_data) {
				if (i.indexOf("_all") != -1) {
					allstr = '<span style="color:red;">' + i + '</span> : ' + this.performance_data[i] + ' sec </BR> ';
					continue;
				}
				qstr += i + ' : ' + this.performance_data[i] + ' sec </BR> ';
			}
			return qstr + allstr + '</BR> ';
		}
	}
	return SSPerformanceMeas;
}());