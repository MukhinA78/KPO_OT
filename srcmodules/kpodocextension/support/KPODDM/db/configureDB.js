// File: kpoddm/db/configureDB.js
var app = angular.module('myApp', ['MavAngularDirectives']);

app.filter("toArray", function() {
	return function(obj) {
		var result = [];
		angular.forEach(obj, function(val, key) {
			result.push(val);
		});
		return result;
	};
});

app.controller('dbSettingsCtrl', function($scope, $http, $q) {
	$scope.names = dbData.data;
	$scope.commands = dbData.commands;
	$scope.schemaName = dbData.schemaName;

	$scope.runScriptObject = function(scriptName) {
		return runScript(scriptName, "Run SQL script?");
	};

	$scope.runCommand = function(scriptName, confirmMessage) {
		return runScript(scriptName, confirmMessage);
	};
	
	$scope.runHandler = function(funcName, confirmMessage) {
		if (!funcName) {
			return $scope.modalScope.alert("Error", "Handler name is empty", "error");
		}

		return $scope.modalScope.confirm("", confirmMessage, "quest")
		.then(function(res) {
			if (!res) {
				return;
			}

			$scope.modalScope.loading("Please, wait.");

			var params = {
				'func': funcName
			};

			return Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
				})
			)
			.then(function(res) {
				if (res.ok) {
					$scope.modalScope.close();

					return $scope.modalScope.alert("", "Operation completed successfully.", "message")
					.then(function() {
						window.location.reload();
					});
				}

				throw new Error(res.errMsg || "Unknown error");
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			});
		});
	};

	function runScript(scriptName, confirmMessage) {
		if (!scriptName) {
			return $scope.modalScope.alert("Error", "SQL script name is empty", "error");
		}

		return $scope.modalScope.confirm("", confirmMessage, "quest")
		.then(function(res) {
			if (!res) {
				return;
			}

			$scope.modalScope.loading("Please, wait.");

			var params = {
				'func': 'kpoddm.runSQLScript',
				'scriptName': scriptName
			};

			return Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
				})
			)
			.then(function(res) {
				if (res.ok) {
					$scope.modalScope.close();

					return $scope.modalScope.alert("", "Operation completed successfully.", "message")
					.then(function() {
						window.location.reload();
					});
				}

				throw new Error(res.errMsg || "Unknown error");
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			});
		});
	}
});