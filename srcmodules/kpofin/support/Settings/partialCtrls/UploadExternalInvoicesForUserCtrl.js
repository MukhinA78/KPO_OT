app.controller('UploadExternalInvoicesForUserCtrl', function($scope, $timeout) {
	gvars.controllerInstances['UploadExternalInvoicesForUserCtrl'] = $scope;
	app.controllers['UploadExternalInvoicesForUserCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		gv : gvars,
		tr : gvars.tr,
		settings:{
			DocTypes : "[]"
		},
		init : function() {
			$scope.initData();
			$scope.prettyPrint();
			setTimeout(function() {$scope.$apply();});
		},
		prettyPrint : function(){
			const textarea = document.getElementById('json-input-ext-usr');
			$scope.formatTextareaJSON(textarea);
		},
		formatJSONWithLineBreaks : function(jsonString) {
		    try {
		        // Сначала парсим JSON
		        const jsonObject = JSON.parse(jsonString);
		        
		        // Форматируем с кастомным обработчиком для строк
		        return $scope.formatJSONWithCustomStringifier(jsonObject, 0);
		    } catch (error) {
		        throw new Error(`Невалидный JSON: ${error.message}`);
		    }
		},

		formatJSONWithCustomStringifier : function(data, depth = 0, indent = '  ') {
		    const currentIndent = indent.repeat(depth);
		    
		    if (Array.isArray(data)) {
		        if (data.length === 0) return '[]';
		        
		        // Определяем, нужно ли разбивать массив на несколько строк
		        const shouldBreak = data.some(item => 
		            typeof item === 'object' && item !== null || 
		            Array.isArray(item) ||
		            (typeof item === 'string' && item.includes('\n'))
		        ) || data.length > 3;
		        
		        if (shouldBreak) {
		            const items = data.map(item => 
		                indent.repeat(depth + 1) + $scope.formatJSONWithCustomStringifier(item, depth + 1, indent)
		            ).join(',\n');
		            return `[\n${items}\n${currentIndent}]`;
		        } else {
		            const items = data.map(item => 
		                $scope.formatJSONWithCustomStringifier(item, 0, indent)
		            ).join(', ');
		            return `[${items}]`;
		        }
		    }
		    
		    if (typeof data === 'object' && data !== null) {
		        const keys = Object.keys(data);
		        if (keys.length === 0) return '{}';
		        
		        const items = keys.map(key => {
		            const value = $scope.formatJSONWithCustomStringifier(data[key], depth + 1, indent);
		            return `${indent.repeat(depth + 1)}"${key}": ${value}`;
		        }).join(',\n');
		        
		        return `{\n${items}\n${currentIndent}}`;
		    }
		    
		    if (typeof data === 'string') {
		        // Критически важная часть: правильно экранируем строку
		        // JSON.stringify правильно экранирует все специальные символы
		        return JSON.stringify(data);
		    }
		    
		    // Для всех остальных типов используем стандартный JSON.stringify
		    return JSON.stringify(data);
		},
		
		formatTextareaJSON : function(textarea, validate = true) {
		    const input = textarea.value;
		    
		    if (!input.trim()) {
		        return; // Не форматируем пустую строку
		    }
		    
		    try {
		        //const formatted = $scope.formatJSONSimple(input);
		        const formatted = $scope.formatJSONWithLineBreaks(input);
		        
		        // Сохраняем позицию курсора
		        const start = textarea.selectionStart;
		        const end = textarea.selectionEnd;
		        
		        // Устанавливаем отформатированное значение
		        textarea.value = formatted;
		        
		        // Восстанавливаем позицию курсора (корректируем, так как текст изменился)
		        // В этом случае лучше переместить курсор в начало
		        textarea.setSelectionRange(0, 0);
		        
		        // Прокручиваем к началу
		        textarea.scrollTop = 0;
		        
		    } catch (error) {
		        if (validate) {
		            // Показываем сообщение об ошибке
		            alert(`Ошибка форматирования JSON:\n${error.message}`);
		            
		            // Подсвечиваем проблемную область (если можем определить позицию ошибки)
		            if (error.message.includes('position')) {
		                const match = error.message.match(/position (\d+)/);
		                if (match) {
		                    const position = parseInt(match[1], 10);
		                    textarea.focus();
		                    textarea.setSelectionRange(position, position + 1);
		                }
		            }
		        }
		        // Если не нужно валидировать, возвращаем исходный текст
		        textarea.value = input;
		    }
		},
		
		saveSettings : function() {
			
			if( $scope.settings ) {
				var item, i;
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.SaveUploadExternalInvoicesForUserSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
						return null;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function() { $scope.$apply(); } );
				} )
			}
		},
		
		initData : function() {
			$scope.settings = gvars.UploadExternalInvoicesForUserSettings;
		}
	};
	$timeout(function() {
		$scope = $.extend($scope, scopeBody);
		$scope.init();
	});
})