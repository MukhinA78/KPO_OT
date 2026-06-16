Ext.define('Ext.ux.MoreFields', {
    extend:'Ext.form.FieldContainer',
	xtype: 'morefields',
    mixins:{  
		// фактически это нужно только для form.getForm().getFields()	
        field:'Ext.form.field.Field'
    },
    editing: false,    
    //configurables
    combineErrors: true,
    msgTarget: 'under',    
    layout: 'hbox',
	fields: [],
    readOnly: false,
	extraId: undefined,
	originalValue: undefined,
	// будет ссылка на сел модель грида, для операция с дом
    gridModel: undefined,
	maxMultiRows: undefined,
	minMultiRows: undefined,
	multyQueryParams:undefined,
	parentObj:undefined,
    initComponent: function(){
	
        var me = this,
            i = 0,
            key,
            tab;  
	
			
		if(!me.isInited){
			me.fields = [];
			
			me.extraId = me.itemId;	
			var field = Ext.apply({
						format:me.dateFormat,
						flex:1,
						itemId: 'mainField' + me.extraId,
						allowBlank: me.allowBlank,
						blankText: me.blankText,
						isFormField: false, //exclude from field query's
						listeners: {
							scope: me
						},
						//selectOnFocus: true,
						submitValue:false,
						validateOnChange: false,
						xtype: 'triggerfield',
						trigger1Cls:'x-form-clear-trigger',
						onTrigger1Click:function(){
							this.setValue(undefined);
						}
					},me.dateConfig);
					
			
			var button = Ext.apply({
						format:me.hourFormat,
						text: '',
						icon: '/img/sscaseappearance/css/images/plus.png',
						itemId: 'addField' + me.extraId,
						tabIndex: -1,
						width: 22,
						style: 'margin: 0px 0px 0 2px;',
						isFormField:false, //exclude from field query's
						listeners: {
							'click': function(){
								//me.addField();
								me.mayAddFieldQuery();
							},
							scope: me
						},
						xtype: 'button'
					},me.timeConfig);
				
			Ext.apply(me,
				me.wrapObj(field, button)
			);
		}
		me.callParent();
		if(!me.isInited){ 
			me.mainField = me.down('#mainField' + me.extraId);
			me.addButton = me.down('#addField' + me.extraId);
			// наше основное поле всегда будет первым в массиве полей
		
			me.fields[0] = me.mainField;
			me.panel = me.down('#outerPanel' + me.extraId);
		}
		me.buttons = [];

    },
	wrapObj: function(field, button){
		var me = this;
		return {
				//itemId: 'wrap',
				cls: 'wrap',
				xtype: 'panel',
				layout: 'fit',
				items: [
					{
						xtype: 'panel',
						layout: 'anchor',
						//padding: '5 5 5 5',
						bodyPadding: 5,
						border: 0,
						shadow: true,
						items: [
							{
								xtype: 'panel',
								layout: 'hbox',
								border: 0,
								flex: 1,
								padding: '0 0 0 0',
								bodyPadding: '0 0 5 0',
								items: 
								( !me.maxMultiRows || !(me.maxMultiRows == me.minMultiRows ) )?
								[
									field,
									button
								]:field
								
							},
							{
								itemId: 'outerPanel' + me.extraId,
								cls: 'outerPanel',								
								flex: 1,
								border: 0,
								padding: '0 0 0 0',
								xtype: 'panel',
								//layout: 'vbox',
								layout: 'anchor', // ivlev
								items: []
							}
						]
					}
				]
			}
	},
	isValid: function(){
		var me = this;
		if(!me.allowBlank){
			var flag = true;
			Ext.each(me.fields, function(){
				if (!this.isValid()){
					flag = false;
				}
			});
			return flag;
		} else {
			return true;
		}
	},
	mayAddFieldQuery: function(){
		var me = this;
		
		if (!me.multyQueryParams){
	
			me.addField();
		}else{

			var params = me.multyQueryParams
			params.func = 'sscasewfappearance.AttrValueAdd'

			params.AttrFieldIndex = me.fields.length+1

			Ext.Ajax.request({
			
				method: 'POST',
				url: document.location.pathname,
				params: params,
				defaultHeaders: {
					"Content-Type": "application/x-www-form-urlencoded"
				},
				success: function(response){
					
					var json = {}	
					//response.responseText = "{OK:true, errMsg:'кэннот гет нодэ бай айди', may:true}"
					try{
						json = eval( '(' + response.responseText + ')' );
					}catch(ex){
						json.OK = false
					}
					
					if (!json.OK){
						if (json.errMsg){
							Ext.CARDFUNCTIONS.msg('Ошибка :-(', json.errMsg , true)
						}else{
						
							Ext.CARDFUNCTIONS.msg('ответ сервера', response.responseText , true)
						}
					}else{
					
						if (json.AttrCacheID && me.parentObj){
							
							me.parentObj.AttrCacheID = json.AttrCacheID
						}
						
						if (json.may==true){
							
							me.addField();
						}else{
							Ext.CARDFUNCTIONS.msg('Нельзя это делать', 'Нельзя это делать', true)
						}
					}
					
				}
			})
		}
	},
	mayDeleteFieldQuery: function(that){
		var me = this;
		if (!me.multyQueryParams){
		
			me.deleteField(that);
		}else{
		
			var params = me.multyQueryParams
			params.func = 'sscasewfappearance.AttrValueDel'
			params.AttrFieldIndex = that.fieldIndex + 2
			
			Ext.Ajax.request({
			
				method: 'POST',
				url: document.location.pathname,
				params: params,
				defaultHeaders: {
					"Content-Type": "application/x-www-form-urlencoded"
				},
				success: function(response){
					
					var json = {}	
					//response.responseText = "{OK:true, errMsg:'кэннот гет нодэ бай айди', may:true}"
					try{
						json = eval( '(' + response.responseText + ')' );
					}catch(ex){
						json.OK = false
					}
					
					if (!json.OK){
						if (json.ErrMsg){
							Ext.CARDFUNCTIONS.msg('Ошибка :-(', json.ErrMsg , true)
						}else{
						
							Ext.CARDFUNCTIONS.msg('ответ сервера', response.responseText , true)
						}
					}else{
					
						if (json.AttrCacheID && me.parentObj){
							
							me.parentObj.AttrCacheID = json.AttrCacheID
						}
						
						if (json.may==true){
						
							me.deleteField(that);
						}else{
							Ext.CARDFUNCTIONS.msg('Нельзя это делать', 'Нельзя это делать', true)
						}
					}
					
				}
			})
		}
	},
	addField: function(){
	
		
		var me = this;
		
		if (me.maxMultiRows && me.fields.length >= me.maxMultiRows) {
		
			return false
		}
		
		var field = me.createField();
		me.fields[me.fields.length] = field;
		var panel = me.wrapField(field);
		me.panel.add(panel);
	},
	// создать поле
	createField: function(setValue){
	
		var me = this;
		return  Ext.create('Ext.form.field.Trigger', {
					flex:1,
					width: '100%',
					padding: '10 0 0 0',
					//record: me.record,
					submitValue:false,
					value: (setValue)? setValue: '',
					trigger1Cls:'x-form-clear-trigger',
					onTrigger1Click:function(){
						this.setValue(undefined);
					}
				});
	

	},
	// оставляем в массиве элементов не больше лимита, первый инпут, остается даже если передать 0.
	clearFields: function(limit){
		var me = this;
		if(limit === undefined || limit === 0){
			limit = 1;
		}
		if(limit < me.fields.length){
			// уничтожаем все лишние объекты полей.
			for (i = limit ; i < me.fields.length; i++){
				Ext.destroy(me.fields[i]);
			}
			for (i = limit ; i < me.buttons.length; i++){
				Ext.destroy(me.buttons[i]);
			}
			me.fields = me.fields.splice(0, limit)//[me.fields[0]];
			me.buttons = me.buttons.splice(0, limit)
		}
		//console.log(me.fields.length,me.fields);
	},

    // private
    beforeDestroy: function(){
        Ext.destroy(this.fieldCt);
        this.callParent(arguments);
    },
    
    // private
    delegateFn: function(fn){
        this.items.each(function(item){
            if (item[fn]) {
                item[fn]();
            }
        });
    },
    
    // inherited docs
    getErrors: function(){
        return undefined; //[].concat(this.dateField.getErrors()).concat(this.hourField.getErrors()).concat(this.minuteField.getErrors());
    },
    
    getValue: function(){
		var me = this;
		var array = [];
		Ext.each(me.fields, function(item){
			if(item.value){
				if (item.getValue){
					array[array.length] = item.getValue();
				}else{
					array[array.length] = item.value;
				}
			}
		});

		return array;
    },
	deleteField: function(that){
		var me = this;
		var i;
		
		if (me.fields.length <= me.minMultiRows) return false;
		
		me.fields.splice (that.fieldIndex,1);
		me.buttons.splice (that.fieldIndex,1);
		
		that.up().up().remove(that.up());
	
		for (i=that.fieldIndex+1;i<=me.fields.length;i++){
			me.buttons[i].fieldIndex--;
		};
		
		me.fireEvent("change")
		
	},
	wrapField: function(field){
			var me = this;
		if ( !me.maxMultiRows || !(me.maxMultiRows == me.minMultiRows ) ){
			
		

			me.buttons[me.fields.length] = Ext.create("Ext.button.Button",{
				text: '',
				//cls: 'icon-minus',
				icon: '/img/sscaseappearance/css/images/minus.png',
				itemId: 'deleteField',
				fieldIndex: me.fields.length - 1,
				tabIndex: -1,
				width: 22,
				style: 'margin: 0 0 6 2;',
				isFormField:false, //exclude from field query's
				listeners: {
					'click': function(){
						me.deleteField(this);
					}
				}
			});
			return Ext.create("Ext.panel.Panel",{
				layout: 'hbox',
				border: 0,
				width: '100%',
				flex: 1,
				padding: '0 0 0 0',
				items: [
					field,
					me.buttons[me.fields.length]
			]});
	
		}else{
			return Ext.create("Ext.panel.Panel",{
				layout: 'hbox',
				border: 0,
				width: '100%',
				flex: 1,
				padding: '0 0 0 0',
				items: [
					field
				
			]});
		}
	},
	setValue: function(value){
	//	console.log('MF setvalue',value)
		
		var me = this;
		
		me.suspendEvents(false)
		
		if(value === undefined){
			value = [];
		}
		
				
		if (!Ext.isArray(value)) value = [value]
		me.originalValue = value;

		if (me.maxMultiRows && value.length > me.maxMultiRows){
		
			value = value.slice(0, (me.maxMultiRows-1))
		}
		
		me.clearFields(value.length);
		// первому полю ставим значение первого элемента из значений
		me.fields[0].setValue((value[0])? value[0]: '');
		value = value.slice(1, value.length);
		// если значений больше чем 1, создаем новые поля или заполняем уже существующие.
		if(value.length >= 1){
			var currentIndex = 0;
			var panel;
			Ext.each(value, function(item){
				//console.log(item)
				currentIndex++;
				if(typeof me.fields[currentIndex] == 'object'){
					me.fields[currentIndex].setValue(item);
					//console.log(me.fields[currentIndex]);
				} else {
					var index = me.fields.length;
					me.fields[index] = me.createField(item);
					if(me.panel){
						panel = me.wrapField(me.fields[index]);
						me.panel.add(panel);
					}
				}
			});	
		};
		
		// ставим высоту родителя по количеству полей
		//if(me.gridModel){
		//	me.setParentRowHeight();
		//}
		me.resumeEvents();	
    },
    // private
    onDisable : function(){

		var me = this
		Ext.each(me.fields,function(){
		
			this.disable()
		})
		
    },
	// private
	onEnable : function(a,b,c,d){

		var me = this
		Ext.each(me.fields,function(){
		
			this.enable()
		})
		
    },
    
    // private
    onEnable : function(){
        this.delegateFn('enable');
    },
    setCaretPosition: function (elem, caretPos) {
		//var elem = document.getElementById(elemId);

		if(elem != null) {
			if(elem.createTextRange) {
				var range = elem.createTextRange();
				range.move('character', caretPos);
				range.select();
			}
			else {
				if(elem.selectionStart) {
					elem.focus();
					elem.setSelectionRange(caretPos, caretPos);
				}
				else
					elem.focus();
			}
		}
	}

    

});

//eo file