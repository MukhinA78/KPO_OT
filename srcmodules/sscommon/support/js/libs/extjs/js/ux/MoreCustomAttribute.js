
Ext.define('Ext.ux.MoreCust', {
    extend:'Ext.form.FieldContainer',
	xtype: 'morecust',
    mixins:{  
		// фактически это нужно только для form.getForm().getFields()	
        field:'Ext.form.field.Field'
    },
    editing: false,    
    //configurables
    combineErrors: true,
    msgTarget: 'under',    
    layout: 'hbox',
	colFields:5,
	fields:[],
	//fields1: [],
	//fields2: [],
    readOnly: false,
	extraId: undefined,
	originalValue: undefined,
	// будет ссылка на сел модель грида, для операция с дом
    gridModel: undefined,
	store: undefined,
	maxMultiRows: undefined,
	minMultiRows: undefined,
	multyQueryParams:undefined,
	parentObj:undefined,
	
    initComponent: function(){
	
        var me = this,
            i = 0,j,
            key,
            tab;  
		AAA = me
		for (i=0;i<me.colFields;i++){
			me.fields[i] = [];
		}
			
		if(!me.isInited){
		
			
			
			me.extraId = me.itemId;	
			
			for (j=0;j<me.colFields;j++){
				
				me.fields[j][0] = me.createField(j,undefined)
			}
			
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
								me.mayAddFieldQuery();
							},
							scope: me
						},
						xtype: 'button'
					},me.timeConfig);
					//me.items = me.wrapObj(field1,field2, button)
					
			
			
			Ext.apply(me, me.wrapObj(button));
		}
		me.callParent();
		if(!me.isInited){ 

			me.panel = me.down('#outerPanel' + me.extraId);
		}
		me.buttons = [];
		//AAA = me
    },
	wrapObj: function(button){
		var me = this;
		var newfields = []
		var j
		
		for (j=0;j<me.colFields;j++){
		
			newfields.push(me.fields[j][0]);
		}
		
		
		return {
				//itemId: 'wrap',
				cls: 'wrap',
				xtype: 'panel',
				layout: 'fit',
				border: 0,
				padding: '0 0 0 0',
				bodyPadding: '0 0 0 0',
				items: [
					/*{
						xtype: 'panel',
						bodyPadding: '5 5 0 0',
						border: 0,
						shadow: true,
						items: [*/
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
						
										Ext.create("Ext.panel.Panel",{
											layout: 'vbox',
											flex: 1,
											//border: 0,
											items: newfields
										}),
									button
								]:[
									
								
										Ext.create("Ext.panel.Panel",{
										layout: 'vbox',
										//border: 0,
										flex: 1,
										items: newfields[0]
										})
								]
								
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
				//]
		//	}
	},
	isValid: function(){
		var me = this;
		if(!me.allowBlank){
			var flag = true;
			Ext.each(me.fields, function(FLDS){
				Ext.each(FLDS, function(){				
					if (!this.isValid()){
						flag = false;
					}
				});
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
			params.AttrFieldIndex = me.fields[0].length+1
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
		
		if (me.maxMultiRows && me.fields1.length >= me.maxMultiRows) {
		
			return false
		}
		
		var newind = me.fields[0].length
		
		for (var j=0;j<me.colFields;j++){
		
			me.fields[j][newind] = me.createField(j,undefined);
		}
	
		var panel = me.wrapFields(newind);
		me.panel.add(panel);
	},
	
	createField: function(j, setValue){
		
		var me = this;
		var NEWFIELD;

		if (j==0){
		
			NEWFIELD = Ext.create('SSCombobox', {
				flex:1,
				width: '100%',
				padding: '10 0 0 0',
				border: 0,
				//record: me.record,
				store:me.store,//Ext.CARDData.attributesStores.users,
				submitValue:false,
				value: (setValue)? setValue: '',
				fieldLabel: "Нарушение",
			//	labelAlign:"top",
				trigger1Cls:'x-form-clear-trigger',
				onTrigger1Click:function(){
					this.setValue(undefined);
				},
				queryMode: 'local',
					displayField: 'name',
					valueField: 'id'
					,listConfig: { //MUKHIN!!!!!!!!!!!!!!!!!!!!!!!!
							tpl: Ext.create('Ext.XTemplate',
											'<ul><tpl for=".">',
											'<tpl if="xindex == 1 || this.getGroupStr(parent[xindex-2]) != this.getGroupStr( values)">',
											'<li class="x-combo-list-group" style="color:blue;"><b>{[this.getGroupStr(values)]}</b></li>',
											'</tpl>',
											'<li role="option" class="x-boundlist-item" style="padding-left: 12px">{name}</li>',
											'</tpl>' +
											'</ul>',
											{
												getGroupStr: function ( values) {
																//console.log( itemValue.multivalue );
																return values.group
												}
											}
							)
						}
			});
		
		}else
		if (j==1){
			NEWFIELD = Ext.create('Ext.form.field.TextArea', {
					flex:1,
					width: '100%',
					padding: '10 0 0 0',
					//record: me.record,
					submitValue:false,
					value: (setValue)? setValue: '',
					fieldLabel: "Уточнение нарушения",
					//labelAlign:"top",
					trigger1Cls:'x-form-clear-trigger',
					onTrigger1Click:function(){
						this.setValue(undefined);
					}
				});
		}else
		if (j==2){
				NEWFIELD = Ext.create('Ext.form.field.TextArea', {
					flex:1,
					width: '100%',
					padding: '10 0 0 0',
					//record: me.record,
					submitValue:false,
					value: (setValue)? setValue: '',
					fieldLabel: "Уточнение для Описания",
					//labelAlign:"top",
					trigger1Cls:'x-form-clear-trigger',
					onTrigger1Click:function(){
						this.setValue(undefined);
					}
				});
		}else
		if (j==3){
				NEWFIELD = Ext.create('Ext.ux.DateTime', {		
						xtype: 'datetime',
						fieldLabel: "Дата протокола",
						flex:1,
						width: '100%',
						allowBlank:true,
						padding: '10 0 0 0'//,
						//value: (setValue)? setValue: ''
						
					});//new Ext.ux.DateTime({selectOnFocus: true})
				NEWFIELD.setValue(setValue)
		}else
		if (j==4){
		
			NEWFIELD = Ext.create('Ext.form.field.Text', {
					flex:1,
					width: '100%',
					padding: '10 0 0 0',
					//record: me.record,
					submitValue:false,
					value: (setValue)? setValue: '',
					fieldLabel: "Номер протокола",
					//labelAlign:"top",
					trigger1Cls:'x-form-clear-trigger',
					onTrigger1Click:function(){
						this.setValue(undefined);
					}
				});
		}
		return NEWFIELD
	},
	// оставляем в массиве элементов не больше лимита, первый инпут, остается даже если передать 0.
	clearFields: function(limit){
		var me = this;
		var i,j
		if(limit === undefined || limit === 0){
			limit = 1;
		}
		
		if(limit < me.fields[0].length){
			
			for (j = 0 ; j < me.fields.length; j++){
				for (i = limit ; i < me.fields1.length; i++){
					
					Ext.destroy(me.fields[j][i]);
				}
				me.fields[j]  = me.fields[j].splice(0, limit);
			}
			
			for (i = limit ; i < me.buttons.length; i++){
				Ext.destroy(me.buttons[i]);
			}
			me.buttons = me.buttons.splice(0, limit)
		}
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
		var valuesArray = [];
		
		for (var i=0;i<me.fields[0].length;i++){
			//console.log('getvalFromFields['+i+']')
			var val = me.getvalFromFields(i);
			
			valuesArray.push(val)
		}
		
		return valuesArray;
    },
	deleteField: function(that){
		
		var me = this;
		var i,j;
		
		//console.log('DELETE ',that.fieldIndex)
		/*var ss
		ss = ''
		for (i=0;i<me.fields[0].length;i++) ss+=' ' + me.fields[0][i].id
		console.log('pre=',ss)*/
		
		if (me.fields[0].length <= me.minMultiRows) return false;
		for (j=0;j<me.fields.length;j++){
		
			Ext.destroy(me.fields[j][that.fieldIndex+1]);
			//me.fields[j][that.fieldIndex+1]
			me.fields[j].splice(that.fieldIndex+1,1);
		}

		me.buttons.splice (that.fieldIndex,1);
		
		that.up().up().remove(that.up());
		
		for (i=that.fieldIndex+1;i<me.fields[0].length;i++){
			//console.log('buttons[' + i + '] = ', me.buttons[i] )
			me.buttons[i].fieldIndex--;
		};
		
		
		
		me.fireEvent("change")
		/*ss = ''
		for (i=0;i<me.fields[0].length;i++) ss+=' ' + me.fields[0][i].id
		console.log('pos=',ss)
		ss = ''
		for (i=0;i<me.fields[0].length;i++) ss+=' ' + me.fields[0][i].store
		console.log('pos=',ss)*/
	},
	wrapFields: function(IND){
		var me = this
		var newfields = []
	
		for (j=0;j<me.colFields;j++){
		
			newfields.push(me.fields[j][IND]);
			//newfields = me.fields[j][IND]
			
		}
		//console.log('IND=',IND,newfields)
		if ( !me.maxMultiRows || !(me.maxMultiRows == me.minMultiRows ) ){

			me.buttons[IND] = Ext.create("Ext.button.Button",{
				text: '',
				//cls: 'icon-minus',
				icon: '/img/sscaseappearance/css/images/minus.png',
				itemId: 'deleteField' + me.extraId,
				fieldIndex: IND - 1,
				tabIndex: -1,
				width: 22,				
				style: 'margin: 0 0 6 2;',
				isFormField:false, //exclude from field query's
				listeners: {
					'click': function(){
						me.mayDeleteFieldQuery(this);
					}
				}
			});
			
			
			return {
				layout: 'hbox',
				border: 0,
				//width: 300,
				//flex: 1,
				padding: '0 0 5 0',
				//bodyPadding: 5,
				items: [
					{
						layout: 'vbox',
						flex: 1,
						items: newfields
					},
					me.buttons[IND]
				]
			};
			
		}else{
			return Ext.create("Ext.panel.Panel",{
				layout: 'hbox',
				border: 0,
				width: '100%',
				flex: 1,
				padding: '0 0 0 0',
				items: newfields
			});
		}
	},
	getvalFromFields: function(i){
	
		var me = this
		var retjson = [];
		var j,val,valId,jet

		for (j=0;j<me.colFields;j++){
		
			jet = {}
			
			if (j==0){
			
				val = me.fields[j][i].getValue()
				valId = me.fields[j][i].findRec(val)
		
				if ( valId ){
				
					jet.value = valId.data.name
					jet.valueId = valId.data.id
				}else{
				
					jet.value = ''
					jet.valueId = undefined
				}
			}else
			if (j==1){
				
				jet.value = me.fields[j][i].getValue()
			}else
			if (j==2){
				
				jet.value = me.fields[j][i].getValue()
			}else
			if (j==3){
			
				val =  me.fields[j][i].getValue()
				
				if(Ext.isDate(val)){
				
					if(me.fields[j][i].format){
					
						jet.value = Ext.util.Format.date(val, me.fields[j][i].format);
			
					}
				}	 
				
				
				
				
			}else
			if (j==4){
			
				jet.value = me.fields[j][i].getValue()
			}
			
			retjson.push(jet)
		}

		return JSON.stringify(retjson)
	},
	setvalToFields: function(i,VALUE){
		var me = this
		var j
		var vl = []
		var createmode = true
		try{
			vl = eval("("+ VALUE +")" )
		}catch(ex){
		}
		if (!vl)return
		if(typeof me.fields[0][i] == 'object'){
			createmode = false
		}
		
		for (j=0;j<me.colFields;j++){
			
			var valueToSet = undefined;

			if (vl[j]){
				if (j==0){

					valueToSet = (vl[j].valueId)? vl[j].valueId: undefined;
				}else
				if (j==1){
				
					valueToSet = (vl[j].value)? vl[j].value: undefined;
				}else
				if (j==2){
				
					valueToSet = (vl[j].value)? vl[j].value: undefined;
				}else
				if (j==3){
				
					valueToSet = (vl[j].value)? vl[j].value: undefined;
				}else
				if (j==4){
				
					valueToSet = (vl[j].value)? vl[j].value: undefined;
				}
			}
			
			if (createmode){
			
				me.fields[j][i] = me.createField( j, valueToSet );
			}else{
			
				me.fields[j][i].setValue(valueToSet);
			}
			
		}
		if (createmode){
			var panel = me.wrapFields(i);
			me.panel.add( panel );
		}
	},
	setValue: function(value){
		//console.log('MF setvalue',value)
		var me = this;
		var j,N;
		me.suspendEvents(false)
		
		if(value === undefined){
			value = [];
		}
		
				
		if (!Ext.isArray(value)) value = [value]
		me.originalValue = value;

		if (me.maxMultiRows && value.length > me.maxMultiRows){
		
			value = value.slice(0, (me.maxMultiRows-1))
		}
		
		me.clearFields( value.length );
		
		for (i=0; i<value.length; i++){
		
			me.setvalToFields( i, value[i] )
		}
			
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
    /*
    // private
    onEnable : function(){
        this.delegateFn('enable');
    },*/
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



//========================================================================================================================================================
//========================================================================================================================================================
//========================================================================================================================================================
//========================================================================================================================================================
//========================================================================================================================================================\
