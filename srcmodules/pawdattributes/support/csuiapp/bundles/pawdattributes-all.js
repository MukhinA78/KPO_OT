

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdintfield/pawdintfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return "maxlength=\""
    + this.escapeExpression(((helper = (helper = helpers.maxLength || (depth0 != null ? depth0.maxLength : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"maxLength","hash":{},"data":data}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var stack1;

  return "placeholder=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1), depth0))
    + "\"\r\n         ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return "placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"7":function(depth0,helpers,partials,data) {
    var stack1;

  return "size=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1), depth0))
    + "\"";
},"9":function(depth0,helpers,partials,data) {
    var helper;

  return "name=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{},"data":data}) : helper)))
    + "\"";
},"11":function(depth0,helpers,partials,data) {
    var helper;

  return "data-"
    + this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"13":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"15":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{},"data":data}) : helper)))
    + "\" ";
},"17":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{},"data":data}) : helper)))
    + "\" ";
},"19":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"21":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaRequired || (depth0 != null ? depth0.ariaRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaRequired","hash":{},"data":data}) : helper)))
    + "\"";
},"23":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"25":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(26, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"26":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{},"data":data}) : helper)))
    + "\" tabindex=\"0\"></div>\r\n        </div>\r\n";
},"28":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "      <a href=\""
    + this.escapeExpression(((helper = (helper = helpers.absUrl || (depth0 != null ? depth0.absUrl : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"absUrl","hash":{},"data":data}) : helper)))
    + "\" target=\"_blank\"\r\n          title=\""
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1),{"name":"if","hash":{},"fn":this.program(29, data, 0),"inverse":this.program(31, data, 0),"data":data})) != null ? stack1 : "")
    + "\"\r\n        "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(33, data, 0),"inverse":this.program(35, data, 0),"data":data})) != null ? stack1 : "")
    + ">\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(37, data, 0),"inverse":this.program(39, data, 0),"data":data})) != null ? stack1 : "")
    + "        </a>\r\n";
},"29":function(depth0,helpers,partials,data) {
    var stack1;

  return this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1), depth0));
},"31":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)));
},"33":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{},"data":data}) : helper)))
    + "\" ";
},"35":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n          aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"";
},"37":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"39":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"41":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "        <button title=\""
    + this.escapeExpression(((helper = (helper = helpers.tooltip || (depth0 != null ? depth0.tooltip : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"tooltip","hash":{},"data":data}) : helper)))
    + "\"\r\n        \r\n          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(42, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n          "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(33, data, 0),"inverse":this.program(44, data, 0),"data":data})) != null ? stack1 : "")
    + "        >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(46, data, 0),"inverse":this.program(48, data, 0),"data":data})) != null ? stack1 : "")
    + "        </button>\r\n";
},"42":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"44":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n                aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"\r\n";
},"46":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"48":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"50":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(51, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"51":function(depth0,helpers,partials,data) {
    var helper;

  return "      	<div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n  <input type=\""
    + this.escapeExpression(((helper = (helper = helpers.inputType || (depth0 != null ? depth0.inputType : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"inputType","hash":{},"data":data}) : helper)))
    + "\" id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.maxLength : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0),"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(9, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.data : stack1),{"name":"each","hash":{},"fn":this.program(11, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.attributes : stack1),{"name":"each","hash":{},"fn":this.program(13, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    value=\""
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(15, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(17, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(19, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaRequired : depth0),{"name":"if","hash":{},"fn":this.program(21, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "/>\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(23, data, 0),"inverse":this.program(25, data, 0),"data":data})) != null ? stack1 : "")
    + "\r\n  </div>\r\n</div>\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.options && this.options.type === 'url'",{"name":"xif","hash":{},"fn":this.program(28, data, 0),"inverse":this.program(41, data, 0),"data":data})) != null ? stack1 : "")
    + "    </div>\r\n    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(50, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
},"useData":true});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdintfield_pawdintfield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdintfield/pawdintfield.view',['csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone', 
	'csui/lib/marionette',
	'csui/controls/form/impl/fields/csformfield.view',
	'csui/utils/url',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawdintfield/pawdintfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, 
													$, 
													Backbone, 
													Marionette, 
													FormFieldView, 
													Url, 
													ConnectorFactory, 
													lang, 
													template
												) {
  "use strict";
  
  var PAWDIndegerFieldView = FormFieldView.extend({

    constructor: function PAWDIndegerFieldView(options) {
      FormFieldView.apply(this, arguments);

      var isUrlField = !!options.model.get("options") && !!options.model.get("options").type &&
                       options.model.get("options").type === 'url';
      if (isUrlField) {
        var dstr = this.model.get('data');

        if (this.mode === 'read' && !!this.getUpdatedUrlWithPatterns(this.model.get('data'))) {
          this.curVal = this.getUpdatedUrlWithPatterns(this.model.get('data'));
        }
      }
    },

    events: {
      'keypress @ui.readField': 'onKeyPressRead'
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    getAbsoluteUrl: function(curVal) {
      var updatedData = curVal;
      if (PAWDIndegerFieldView.urlFuncProtocolPattern.test(curVal)) {
        this.connector = this.options.context.getObject(ConnectorFactory);
       updatedData = Url.combine(
            this.connector.connection.url.replace("/api/v1", "") + this.curVal);
      }
      return updatedData;
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          absUrl                 = '',
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      absUrl = this.getAbsoluteUrl(data);
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        absUrl: absUrl,
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    },
    onKeyPressRead: function (event) {
      if (event.keyCode === 13
          && this.model.attributes.options && this.model.attributes.options.type === 'url') {
        window.open(this.model.attributes.data, '_blank');
      }
    },

    allowEditOnEnter: function () {
      var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    allowEditOnClickReadArea: function () {
	  var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    getEditValue: function () {
      var bIsUrl = this.model.attributes.options && (this.model.attributes.options.type === 'url');
      var val = this.ui.writeField.val();

      if (bIsUrl) {
        val = this.getUpdatedUrlWithPatterns(val);
      }

      return val;
    },

    getUpdatedUrlWithPatterns: function (urlValue) {
      if (!!urlValue && !PAWDIndegerFieldView.urlFuncProtocolPattern.test(urlValue) &&
          !PAWDIndegerFieldView.urlProtocolPattern.test(urlValue)) {
        urlValue = 'http://' + urlValue;
      }
      return urlValue;
    }

  }, {
    urlProtocolPattern: /^[a-z0-9]+:\/\//i,
    urlFuncProtocolPattern: /^\?func=[a-z0-9]/i
  } );

  return PAWDIndegerFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawdintfield/alpcsuipawdintfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawdintfield/pawdintfield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDIndegerField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDIndegerField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdnumeric', Alpaca.Fields.CsuiPAWDIndegerField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdnumeric', Alpaca.Fields.CsuiPAWDIndegerField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDIndegerField;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdtxtfield/pawdtxtfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return "maxlength=\""
    + this.escapeExpression(((helper = (helper = helpers.maxLength || (depth0 != null ? depth0.maxLength : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"maxLength","hash":{},"data":data}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var stack1;

  return "placeholder=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1), depth0))
    + "\"\r\n         ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return "placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"7":function(depth0,helpers,partials,data) {
    var stack1;

  return "size=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1), depth0))
    + "\"";
},"9":function(depth0,helpers,partials,data) {
    var helper;

  return "name=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{},"data":data}) : helper)))
    + "\"";
},"11":function(depth0,helpers,partials,data) {
    var helper;

  return "data-"
    + this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"13":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"15":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{},"data":data}) : helper)))
    + "\" ";
},"17":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{},"data":data}) : helper)))
    + "\" ";
},"19":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"21":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaRequired || (depth0 != null ? depth0.ariaRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaRequired","hash":{},"data":data}) : helper)))
    + "\"";
},"23":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"25":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(26, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"26":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{},"data":data}) : helper)))
    + "\" tabindex=\"0\"></div>\r\n        </div>\r\n";
},"28":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "      <a href=\""
    + this.escapeExpression(((helper = (helper = helpers.absUrl || (depth0 != null ? depth0.absUrl : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"absUrl","hash":{},"data":data}) : helper)))
    + "\" target=\"_blank\"\r\n          title=\""
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1),{"name":"if","hash":{},"fn":this.program(29, data, 0),"inverse":this.program(31, data, 0),"data":data})) != null ? stack1 : "")
    + "\"\r\n        "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(33, data, 0),"inverse":this.program(35, data, 0),"data":data})) != null ? stack1 : "")
    + ">\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(37, data, 0),"inverse":this.program(39, data, 0),"data":data})) != null ? stack1 : "")
    + "        </a>\r\n";
},"29":function(depth0,helpers,partials,data) {
    var stack1;

  return this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1), depth0));
},"31":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)));
},"33":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{},"data":data}) : helper)))
    + "\" ";
},"35":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n          aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"";
},"37":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"39":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"41":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "        <button title=\""
    + this.escapeExpression(((helper = (helper = helpers.tooltip || (depth0 != null ? depth0.tooltip : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"tooltip","hash":{},"data":data}) : helper)))
    + "\"\r\n        \r\n          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(42, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n          "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(33, data, 0),"inverse":this.program(44, data, 0),"data":data})) != null ? stack1 : "")
    + "        >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(46, data, 0),"inverse":this.program(48, data, 0),"data":data})) != null ? stack1 : "")
    + "        </button>\r\n";
},"42":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"44":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n                aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"\r\n";
},"46":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"48":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"50":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(51, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"51":function(depth0,helpers,partials,data) {
    var helper;

  return "      	<div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n  <input type=\""
    + this.escapeExpression(((helper = (helper = helpers.inputType || (depth0 != null ? depth0.inputType : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"inputType","hash":{},"data":data}) : helper)))
    + "\" id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.maxLength : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0),"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(9, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.data : stack1),{"name":"each","hash":{},"fn":this.program(11, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.attributes : stack1),{"name":"each","hash":{},"fn":this.program(13, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    value=\""
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(15, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(17, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(19, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaRequired : depth0),{"name":"if","hash":{},"fn":this.program(21, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "/>\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(23, data, 0),"inverse":this.program(25, data, 0),"data":data})) != null ? stack1 : "")
    + "\r\n  </div>\r\n</div>\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.options && this.options.type === 'url'",{"name":"xif","hash":{},"fn":this.program(28, data, 0),"inverse":this.program(41, data, 0),"data":data})) != null ? stack1 : "")
    + "    </div>\r\n    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(50, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
},"useData":true});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdtxtfield_pawdtxtfield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdtxtfield/pawdtxtfield.view',['csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone', 
	'csui/lib/marionette',
	'csui/controls/form/impl/fields/csformfield.view',
	'csui/utils/url',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawdtxtfield/pawdtxtfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, 
													$, 
													Backbone, 
													Marionette, 
													FormFieldView, 
													Url, 
													ConnectorFactory, 
													lang, 
													template
												) {
  "use strict";
  
  var PAWDStringFieldView = FormFieldView.extend({

    constructor: function PAWDStringFieldView(options) {
      FormFieldView.apply(this, arguments);

      var isUrlField = !!options.model.get("options") && !!options.model.get("options").type &&
                       options.model.get("options").type === 'url';
      if (isUrlField) {
        var dstr = this.model.get('data');

        if (this.mode === 'read' && !!this.getUpdatedUrlWithPatterns(this.model.get('data'))) {
          this.curVal = this.getUpdatedUrlWithPatterns(this.model.get('data'));
        }
      }
    },

    events: {
      'keypress @ui.readField': 'onKeyPressRead'
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    getAbsoluteUrl: function(curVal) {
      var updatedData = curVal;
      if (PAWDStringFieldView.urlFuncProtocolPattern.test(curVal)) {
        this.connector = this.options.context.getObject(ConnectorFactory);
       updatedData = Url.combine(
            this.connector.connection.url.replace("/api/v1", "") + this.curVal);
      }
      return updatedData;
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          absUrl                 = '',
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      absUrl = this.getAbsoluteUrl(data);
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        absUrl: absUrl,
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    },
    onKeyPressRead: function (event) {
      if (event.keyCode === 13
          && this.model.attributes.options && this.model.attributes.options.type === 'url') {
        window.open(this.model.attributes.data, '_blank');
      }
    },

    allowEditOnEnter: function () {
      var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    allowEditOnClickReadArea: function () {
	  var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    getEditValue: function () {
      var bIsUrl = this.model.attributes.options && (this.model.attributes.options.type === 'url');
      var val = this.ui.writeField.val();

      if (bIsUrl) {
        val = this.getUpdatedUrlWithPatterns(val);
      }

      return val;
    },

    getUpdatedUrlWithPatterns: function (urlValue) {
      if (!!urlValue && !PAWDStringFieldView.urlFuncProtocolPattern.test(urlValue) &&
          !PAWDStringFieldView.urlProtocolPattern.test(urlValue)) {
        urlValue = 'http://' + urlValue;
      }
      return urlValue;
    }

  }, {
    urlProtocolPattern: /^[a-z0-9]+:\/\//i,
    urlFuncProtocolPattern: /^\?func=[a-z0-9]/i
  } );

  return PAWDStringFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawdtxtfield/alpcsuipawdtxtfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawdtxtfield/pawdtxtfield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDStringField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDStringField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdstring', Alpaca.Fields.CsuiPAWDStringField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdstring', Alpaca.Fields.CsuiPAWDStringField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDStringField;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdnickname/pawdnicknamefield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return ((stack1 = ((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdnickname_pawdnicknamefield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdnickname/pawdnickname.view',['csui/lib/underscore',
	'csui/controls/form/impl/fields/csformfield.view',
	'i18n!csui/controls/form/impl/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawdnickname/pawdnicknamefield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_,
													FormFieldView, 
													lang, 
													template
												) {
  "use strict";
  
  var PAWDNickNameFieldView = FormFieldView.extend({

    constructor: function PAWDNickNameFieldView(options) {
      FormFieldView.apply(this, arguments);
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    },

    allowEditOnEnter: function () {
      return false;
    },

    allowEditOnClickReadArea: function () {
      return false;
    },

    getEditValue: function () {
      var val = this.ui.writeField.val();
      return val;
    }
  } );

  return PAWDNickNameFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawdnickname/alpcsuipawdnicknamefield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
  'pawdattributes/form/fields/pawdnickname/pawdnickname.view',
  'csui/utils/contexts/factories/connector',
  'csui/utils/base',
  'csui/utils/url'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, ConnectorFactory, base, Url) {

  Alpaca.Fields.CsuiPAWDNickNameField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDNickNameField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
      this.ajaxConnector = this.connector.config.formView.node.connector;
    },

    getFieldType: function () {
      return 'text';
    },
    
    getV2UrlPrefix: function() {
      var connector = this.connector.config.context.getObject(ConnectorFactory);
      var updatedData = Url.combine(connector.connection.url.replace("/api/v1", "/api/v2"));
      return updatedData;
    },
    
    postRender: function( callback ) {
      this.base( callback );
      if( !this.data ) {
        var nodeId = null;
        this.node = ( this.connector && this.connector.config && this.connector.config.formView && this.connector.config.formView.node )?this.connector.config.formView.node:null;
        if( this.node ){
          nodeId = this.node.get( 'id' );
        }
        return this.ajaxConnector
        .makeAjaxCall( {
          type: 'POST',
          url: Url.combine( this.getV2UrlPrefix(), 'pawdattributes', 'generateNewNickName' ),
          data: {
              'nodeID': nodeId
          }
        } )
        .done( _.bind( function( response ) {
          this.data =  response.results;
        }, this ) )
        .fail( _.bind( function( jqxhr ) {

        }, this ) )
        .always( _.bind(function() {
          this.showField();
          this.field.parent().addClass("csui-field-" + this.getFieldType());
          if( !this.schema.isVisibleAttribute ){
            this.field.attr("hidden",true);
          }
        }, this ) );
      } else {
        this.showField();
        this.field.parent().addClass("csui-field-" + this.getFieldType());
        if( !this.schema.isVisibleAttribute ) {
          this.field.attr("hidden",true);
        }
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdnickName', Alpaca.Fields.CsuiPAWDNickNameField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdnickName', Alpaca.Fields.CsuiPAWDNickNameField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDNickNameField;
});

csui.define('pawdattributes/models/commonpopUpSqlItem.server.adaptor.mixin',[
    'csui/lib/underscore', 'csui/utils/url'
  ], function (_, Url) {
    'use strict';
    var ServerAdaptorMixin = {
      mixin: function (prototype) {
        return _.extend(prototype, {
          makeServerAdaptor: function (options) {
            return this;
          },
          urlRoot: function () {
            var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
            return Url.combine(apiBase, '/prefix/getSqlData');
          },
          url: function () {
            var url, id = this.get('id');
            var idClause   = "id=" + id, finalClauses;            
            finalClauses  = Url.combineQueryString( idClause );          
            url = Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
            return url;
          },
  
          parse: function (response) {
            var ret = {};
            if( response.results ) {
              ret = response.results;
            } else {
              ret = response;
            }
            return ret;
          }
        });
      }
    };
    return ServerAdaptorMixin;
  });
  
csui.define('pawdattributes/models/commonpopUpSqlItem',['csui/lib/backbone',
'csui/models/mixins/resource/resource.mixin',
'pawdattributes/models/commonpopUpSqlItem.server.adaptor.mixin'
], function ( Backbone, 
              ResourceMixin,
              ServerAdaptorMixin) {
    'use strict';

  var ItemModel = Backbone.Model.extend({
    constructor: function ItemModel( attributes, options) {
      Backbone.Model.prototype.constructor.call(this, attributes, options);
     
      this.makeResource(options)
          .makeServerAdaptor(options);
    },

    clone: function () {
      return new this.constructor(this.attributes, {
        connector: this.connector
      });
    }
  });
  ResourceMixin.mixin(ItemModel.prototype);
  ServerAdaptorMixin.mixin(ItemModel.prototype);

  return ItemModel;
});

csui.define('pawdattributes/form/fields/common/popupsqlpicker/models/items',[
  'csui/lib/underscore', 
  'csui/lib/backbone',
  'csui/utils/url', 
  'pawdattributes/models/commonpopUpSqlItem', 
  'csui/models/mixins/resource/resource.mixin'
], function (_, Backbone, Url, ItemModel, ResourceMixin) {
  'use strict';

  var ItemCollection = Backbone.Collection.extend({

    constructor: function ItemCollection(models, options) {

      Backbone.Collection.prototype.constructor.apply(this, arguments);
      this.makeResource(options);
      options || (options = {});
      this.limit = options.limit || 10;
      this.query = options.query || "";
    },

    model: ItemModel,

    clone: function () {
      return new this.constructor(this.models, {
        connector: this.connector,
        limit: this.limit,
        query: this.query
      });
    },

    urlRoot: function () {
      var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
      return Url.combine(apiBase, "prefix/getData");
    },

    url: function () {
      var limitClause   = "limit=" + this.limit,
          queryClause   = "query=" + encodeURIComponent(this.query),
          finalClauses;
      
      finalClauses  = Url.combineQueryString(limitClause, queryClause );
      return Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
    },

    parse: function (response) {
      if (!_.isEmpty(response.results)) {
        return response.results.data;
      }
      return null;
    }

  });

  ResourceMixin.mixin(ItemCollection.prototype);

  return ItemCollection;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/item',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    return " binf-disabled";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"member-info"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.disabled : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + " binf-pull-left\">\r\n  <span class=\"name binf-pull-left\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "</span>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_form_fields_common_popupsqlpicker_picker_impl_item', t);
return t;
});
/* END_TEMPLATE */
;
csui.define('pawdattributes/form/fields/common/popupsqlpicker/picker/impl/item.view',[
    'csui/lib/underscore',
    'csui/lib/jquery',
    'csui/lib/marionette',
    'csui/utils/base',  
    'hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/item'
  ], function (_, $, Marionette, base, template) {
  
    var ItemView = Marionette.ItemView.extend({
  
      template: template,
      tagName: 'div',
      className: 'kpo-picker-item',
      ui: {
      },
  
      templateHelpers: function () {
        return {
          'name': base.formatMemberName(this.model)
        };
      },
  
      constructor: function ItemView(options) {
        options || (options = {});
        options.disabledMessage || (options.disabledMessage = '');
        Marionette.ItemView.prototype.constructor.call(this, options);
      },
  
      onRender: function () {
  
      },
  
      onDestroy: function () {
        
      }
    });
  
    return ItemView;
  });
  

csui.define('pawdattributes/form/fields/common/popupsqlpicker/picker/nls/picker.lang',{
    "root": true,
    "en-us": false,
    "en": false
  });
csui.define('pawdattributes/form/fields/common/popupsqlpicker/picker/nls/root/picker.lang',{
    placeholderDefault: 'Enter a value...',
    invalidValue: 'Value is not selected',
    noResults: 'No results found',
    clearValue: 'Clear search value'
  });


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/picker',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaLabel || (depth0 != null ? depth0.ariaLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaLabel","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.isRequired || (depth0 != null ? depth0.isRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"isRequired","hash":{}}) : helper)))
    + "\"";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-kpo-control-picker\" role=\"combobox\" aria-expanded=\"false\" aria-haspopup=\"true\">\r\n  <input id=\""
    + this.escapeExpression(((helper = (helper = helpers.id_input || (depth0 != null ? depth0.id_input : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id_input","hash":{}}) : helper)))
    + "\" class=\"typeahead binf-form-control cs-search\" type=\"text\"\r\n         aria-autocomplete=\"list\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaLabel : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isRequired : depth0),{"name":"if","hash":{},"fn":this.program(5, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + " placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholder || (depth0 != null ? depth0.placeholder : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholder","hash":{}}) : helper)))
    + "\"\r\n         aria-expanded=\"false\" role=\"combobox\">\r\n  <div class=\"typeahead cs-search-clear csui-icon formfield_clear\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\"\r\n       aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\" style=\"\" tabindex=\"0\"></div>\r\n  <div class=\"typeahead cs-search-icon icon-sv-search\"></div>\r\n</div>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_fields_common_popupsqlpicker_picker_impl_picker', t);
return t;
});
/* END_TEMPLATE */
;

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/empty.results',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<li class=\"picker-no-results\">\r\n  "
    + this.escapeExpression(((helper = (helper = helpers.noresultsfound || (depth0 != null ? depth0.noresultsfound : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noresultsfound","hash":{}}) : helper)))
    + "\r\n</li>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_fields_common_popupsqlpicker_picker_impl_empty.results', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/picker',[],function(){});
csui.define('pawdattributes/form/fields/common/popupsqlpicker/picker/picker.view',[
    'csui/lib/underscore',
    'csui/lib/jquery',
    'csui/lib/marionette',
    'csui/utils/base',
    'csui/utils/contexts/factories/connector',
    'pawdattributes/models/commonpopUpSqlItem',
    'pawdattributes/form/fields/common/popupsqlpicker/models/items',
    'csui/behaviors/keyboard.navigation/tabable.region.behavior',
    'pawdattributes/form/fields/common/popupsqlpicker/picker/impl/item.view',  // View item drop-down list    
    'i18n!pawdattributes/form/fields/common/popupsqlpicker/picker/nls/picker.lang',
    'hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/picker',
    'hbs!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/empty.results',
    'css!pawdattributes/form/fields/common/popupsqlpicker/picker/impl/picker',
    'csui/lib/bootstrap3-typeahead',
    'csui/lib/jquery.when.all'
  ], function (   _, 
                  $, 
                  Marionette, Base,
                  ConnectorFactory,
                  MemberModel, 
                  MemberCollection,
                  TabableRegionBehavior, 
                  ItemView,
                  lang, 
                  template, 
                  emptyTemplate
              ) {
  
    var PickerView = Marionette.LayoutView.extend({
  
      template: template,
      lang:lang,
      templateHelpers: function () {
        var id2Use = this.options.id_input && this.options.id_input.length > 0 ?
                     this.options.id_input : _.uniqueId('cs-kpo-picker-input');
        return {
          placeholder: this.options.placeholder,
          id_input: id2Use,
          ariaLabel: this.options.ariaLabel ? this.options.ariaLabel : this.options.placeholder,
          idBtnDescription: this.options.descriptionId,
          clearValue: lang.clearValue,
          isRequired: this.options.isRequired
        };
      },
  
      ui: {
        picker: 'div.cs-kpo-control-picker',
        searchbox: 'input.typeahead',
        searchicon: '.typeahead.cs-search-icon',
        searchclear: '.typeahead.cs-search-clear'
      },
  
      behaviors: function () {
        return {
          TabableRegionBehavior: {
            behaviorClass: TabableRegionBehavior
          }
        };
      },
  
      currentlyFocusedElement: function (options) {
        if (!!this.ui.searchclear && $(this.ui.searchclear).is(':visible') && options &&
            options.shiftKey) {
          return this.ui.searchclear;
        } else {
          return this.ui.searchbox;
        }
      },
  
      triggers: {
        'click @ui.searchbox': 'click',
        'click @ui.searchicon': 'click'
      },
  
      events: {
        'keyup @ui.searchbox': 'onKeyUp',
        'keydown @ui.searchbox': 'onKeyDown',
  
        'click @ui.searchclear': 'onClickClear',
        'keydown @ui.searchclear': 'onClickClear',
        'dragstart .typeahead.binf-dropdown-menu li > a': 'onDragMember'
      },
  
      constructor: function PickerView(options) {
        options || (options = {});
        (options.placeholder !== undefined) || (options.placeholder = lang.placeholderDefault);
        options.clearOnSelect || (options.clearOnSelect = false);
        options.items || (options.items = 'all');
        options.delay || (options.delay = 200);
        options.ItemView || (options.ItemView = ItemView);
        options.disabledMessage || (options.disabledMessage = '');
        options.prettyScrolling || (options.prettyScrolling = false);
        var connector;
        if (options.collection) {
          connector = options.collection.connector;
        } else {
          if (!options.context) {
            throw new Error('Context is missing in the constructor options');
          }
          connector = options.context.getObject(ConnectorFactory);
          options.collection = new MemberCollection(undefined, {
            connector: connector,
            memberFilter: options.memberFilter,
            expandFields: options.expandFields,
            limit: options.limit,
            comparator: function (item) {
              return item.get('name').toLowerCase();
            }
          });
        }
        if (!options.model) {
          options.model = new MemberModel(undefined, {connector: connector});
        }
        Marionette.LayoutView.prototype.constructor.call(this, options);
      },
  
      onRender: function () {
        var that = this;
        $(this.ui.searchbox).on("click", _.bind(this.onClickIcon, this));
        var typeaheadOptions = {
          items: this.options.items,
          delay: this.options.delay,
          collection: this.collection,
          //autoSelect: false,
          
          
          minLength: 0,
          searchOnFocus: true,
  
  
          matcher: this._matchMembers,
          sorter: this._sortMembers,
          source: _.bind(this._retrieveTemplatesData, this),
          displayText: _.bind(this._retrieveDisplayText, this),
          highlighter: _.bind(this._renderHighlighter, this),
          afterSelect: _.bind(this._afterSelect, this),
          nextHighlighter: _.bind(this._nextHighlighter, this),
          accessibility: _.bind(this._accessibility, this),
          currentHighlighter: _.bind(this._currentHighlighter, this),
          prettyScrolling: this.options.prettyScrolling,
          appendTo: this.ui.dictrpicker,
          handleNoResults: true,
          emptyTemplate: emptyTemplate({"noresultsfound": lang.noResults}),
          beforeShow: this._beforePositioning,
          afterShow: _.bind(this._positionContainer, this)
        };
        if (this.options.scrollContainerHeight) {
          typeaheadOptions.scrollContainerHeight = this.options.scrollContainerHeight;
        }
        this.ui.searchbox.typeahead(typeaheadOptions);
        if (this.model.get('id')) {
          this.ui.searchbox.val(Base.formatMemberName(this.model));
        }
        this.updateStyles();
        //this.onClickIcon();
      },
  
      onKeyUp: function (e) {
        this.updateStyles();
        if (this.ui.searchbox.val() === "") {
          this.trigger('item:clear');
          this.ui.searchbox.removeAttr('aria-activedescendant');
        }
      },
  
      onClickIcon: function () {
        if (!this.context || !this.context.$scrollContainer.is(":visible")) {
          this.ui.searchbox.typeahead('lookup');
          this.ui.searchbox.focus();
        }
      },
  
      onKeyDown: function (e) {
        if (e.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
          if (e.shiftKey) {
            this.updateStyles();
            this.ui.searchbox.typeahead('hide');
          } else {
            e.preventDefault();
            e.stopPropagation();
            this.ui.searchclear.focus();
          }
        }
      },
  
      onClickClear: function (event) {
        if (event.type === "click" || event.keyCode === 13) {
          this.ui.searchbox.val('');
          this.updateStyles();
          this.trigger('item:clear');
          this.ui.searchbox.removeAttr('aria-activedescendant');
          this.ui.searchbox.typeahead('hide');
          this.ui.searchbox.focus();
        } else if (event.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
          if (event.shiftKey) {
            event.preventDefault();
            event.stopPropagation();
            this.ui.searchbox.focus();
          } else {
            this.updateStyles();
            this.ui.searchbox.typeahead('hide');
          }
        }
      },
  
      onDragMember: function (e) {
        return false;
      },
      updateStyles: function () {
        var clear = this.ui.searchbox.val() && this.ui.searchbox.val().length > 0;
        this.ui.searchclear.css({
          'display': clear ? '' : 'none'
        });
      },
      
      _retrieveDisplayText: function (item) {
          // "id" - is KEY field in our case is RecordID in Dictionary
          return item.get('id');
       },
        
      _retrieveTemplatesData: function (query) {
        // Get live-search data by request
        var self = this;
        self.collection.query = query;
        return self.collection
            .fetch()
            .then(function () {
              return self.collection.models;
            });
      },
  
      _renderHighlighter: function (item) {
        
        var model      = this.collection.findWhere({id: item}),
            MemberView = {};
        
        MemberView = this.options.ItemView;
  
        var view = new MemberView({
          model: model,
          connector: this.collection.connector,
          disabledMessage: this.options.disabledMessage
        });
        return view.render().el;
      },
  
      _matchMembers: function (item) {
        return true;
      },
  
      _sortMembers: function (items) {
        return items;
      },
  
      _afterSelect: function (item) {
        var val = this.options.clearOnSelect ? '' : Base.formatMemberName(item);
        this.ui.searchbox.val(val);
        this.updateStyles();
        this.options.ItemView.pickedValueIsSelected = true;
        this.trigger('item:change', {item: item});
      },
      _currentHighlighter: function (item) {
        return;
      },
      _nextHighlighter: function (item) {
        return;
      },
  
      _accessibility: function (item) {
        this.ui.searchbox.attr('aria-activedescendant', item.attr("id"));
        return;
      },
  
      _beforePositioning: function (context) {  //prevent the visiblity of position adjustment
        var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                             '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
        var form = context.$element.closest(scrollSelector);
        if (form.length > 0) {
          if (context.$appendTo) {
            context.$appendTo.addClass('csui-transparent');
          }
        }
      },
  
      _positionContainer: function (context) {
        var placeVertical = '', controlTop = 0, formTop = 0, formHeight = 0;
        var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                             '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
        var form = context.$element.closest(scrollSelector);
        var contextHeight = context.$scrollContainer.children(
            'ul.typeahead.binf-dropdown-menu').height();
  
        var that = this;
        that.context = context;
        form = form.length > 0 ? form : context.$element.closest('.alpaca-field');
        context.$element.addClass('cs-userfield-height');
        if (form.length > 0) {
          formTop = form.offset().top;
          formHeight = form.height();
          controlTop = context.$element.offset().top;
          if (formTop < 0) {
            formTop = -1 * formTop;
          }
  
          if ((controlTop - formTop) > (formHeight + formTop - controlTop)) {
            if (controlTop > 0 && context.$scrollContainer.height() >
                                  controlTop - form.offset().top) {
              context.$element.css("overflow", "hidden");
              context.$element.perfectScrollbar({suppressScrollX: true});
            }
          }
  
          if (contextHeight < 450) {
            context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').append($("<div" +
                                                                                          " class='picker-spacer'>spacer</div>"));
          }
          context.$scrollContainer.css("height", "auto");
          setTimeout(function () {
            context.$scrollContainer.scrollTop(0);
            context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').find(
                ".picker-spacer").remove();
  
            var inputEle = context.$element;
            Base.adjustDropDownField(inputEle, context.$scrollContainer, true, that,
                that.hidePicker, context.$scrollContainer);
  
            context.$scrollContainer.perfectScrollbar("update");
            if (context.$appendTo) {
              context.$appendTo.removeClass('csui-transparent');
            }
            that.trigger("picker:open");
            that.ui.searchbox.attr("aria-expanded", true);
            that.ui.searchbox.attr('aria-owns', 'user-picker-ul');
          }, 0);
        }
      },
  
      hidePicker: function (view) {
        view.context.$scrollContainer.hide();
        view.trigger("picker:close");
        view.ui.searchbox.attr("aria-expanded", false);
      }
    });
  
    return PickerView;
  
  });
  

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/common/popupsqlpicker/popupsqlpicker',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{}}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"5":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(6, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"6":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{}}) : helper)))
    + "\" tabindex=\"0\"\r\n               data-cstabindex=\"0\"></div>\r\n        </div>\r\n";
},"8":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "      <div class=\"cs-field-read-content\">\r\n        <div class=\"cs-name\">\r\n            <div class=\"view-picker-value-container cs-picker-container-no-hover\">\r\n              <!-- noEdit mode display value -->\r\n              "
    + ((stack1 = ((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n            </div>\r\n        </div>\r\n      </div>\r\n";
},"10":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "      <div class=\"cs-field-read-content placeholder\" role=\"button\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{}}) : helper)))
    + "\"\r\n        tabindex=\"0\" data-cstabindex=\"0\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.noName || (depth0 != null ? depth0.noName : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noName","hash":{}}) : helper)))
    + "\">\r\n        "
    + ((stack1 = ((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n      </div>\r\n";
},"12":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(13, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"13":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n    <div class=\"picker-container\"\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "></div>\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0)})) != null ? stack1 : "")
    + "  </div>\r\n</div>\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(8, data, 0),"inverse":this.program(10, data, 0)})) != null ? stack1 : "")
    + "    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(12, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_common_popupsqlpicker_popupsqlpicker', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/common/popupsqlpicker/popupsqlpicker',[],function(){});
csui.define('pawdattributes/form/fields/common/popupsqlpicker/commonpopupsqlfield.view',['csui/lib/underscore', 
  'csui/lib/jquery', 
  'csui/utils/base',
  'csui/controls/form/impl/fields/csformfield.view',
  'pawdattributes/form/fields/common/popupsqlpicker/picker/picker.view',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
  'hbs!pawdattributes/form/impl/fields/common/popupsqlpicker/popupsqlpicker',
  'css!pawdattributes/form/impl/fields/common/popupsqlpicker/popupsqlpicker',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	
    _, 
    $, 
    base,
    FormFieldView, 
    CommonSqlPopUpPickerView,
    ConnectorFactory, 
    lang, 
    template
  ) {         
  var PAWDCommonSqlPopUpFieldView = FormFieldView.extend({

    constructor: function PAWDCommonSqlPopUpFieldView(options) {
      FormFieldView.apply(this, arguments);
      this.connector = this.options.context.getObject(ConnectorFactory);
      this.dropdownMenuVisible = false;
      this.isInPopover = false;
    },

    ui: {
      readField: '.cs-field-read-content', // There is no button input class in hbs
      readFieldInner: '.cs-field-read-inner',
      pickerContainer: '.picker-container',
      writeField: '.picker-container input',
      readArea: '.cs-field-read',      
      membername: '.view-picker-value-container',
      cancelIcon: '.edit-cancel',
      readContentArea: '.cs-field-read-content',
      dictDisplayName: '.cs-name .view-picker-value-container'
    },

    events: function () {
      var ret = base.isTouchBrowser() ? {} : {
        'mouseover @ui.dictDisplayName': 'displayNameHoverAction',
        'mouseleave @ui.dictDisplayName': 'displayNameLeaveAction',
        'focusout @ui.dictDisplayName': 'removeUnderline',
        'click @ui.dictDisplayName': 'clickDisplayNameAction'
      };

      if (base.isTouchBrowser() && !!this.model.get("schema").readonly) {
        _.extend(ret, {
          'click @ui.dictDisplayName': 'clickDisplayNameAction'
        });
      }

      _.extend(ret, {
        'keyup': 'onKeyUp',
        'keydown': 'onKeyDown',
        'click @ui.cancelIcon': 'onCancelClicked',
        'focusout @ui.writeField': 'onFocusOutWrite',
        'mousedown': 'onMouseDown'
      });

      return ret;
    },

    onRender: function () {

      this.data = this.model.get('data');
      this.editValue = this.data;
      this.curVal = this.editValue;

      this.pickerView = new CommonSqlPopUpPickerView({
        context: this.options.context,
        prettyScrolling: true,
        limit: 20,
        id: _.uniqueId(this.model.get('id')),
        id_input: this.model.get('id'),
        isRequired: this.options.alpacaField && this.options.alpacaField.isRequired(),
        descriptionId: this.options ? this.options.descriptionId : ''
      });
      this.listenTo(this.pickerView, 'item:change', this.onItemChange);
      this.listenTo(this.pickerView, 'picker:open', this.ondictrpickerOpen);
      this.listenTo(this.pickerView, 'picker:close', this.ondictrpickerClose);
      this.listenTo(this.pickerView, 'render', this.disableField);

      this.pickedValueIsSelected = true;
      this.dialogOpen = false;

      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;

      if (this.data.id && this.data.id !== -3) {
        this.pickerView.model.set(this.data);  // write field
        this._keyboardNavigationNotification();        
      }
      this.pickerView.render();
    },

    disableField: function (e) {
      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;
      this.trigger("disable:field");
    },

    ondictrpickerOpen: function (e) {
      this.options.isDropDownOpen = true;
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode');
      if (!!scrollableCols && !scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.addClass('csui-dropdown-open');
      }
      if (!!this.getEditableBehavior().hideActions) {
        this.getEditableBehavior().hideActions(e);
      }
    },

    ondictrpickerClose: function (e) {
      this.options.isDropDownOpen = false;
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode');
      if (!!scrollableCols && scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.removeClass('csui-dropdown-open');
      }
      if (!!this.getEditableBehavior().showActions) {
        this.getEditableBehavior().showActions(e);
      }
    },
    
    clickDisplayNameAction: function (e) {
      // click on displayed value 
      
    },
    displayNameHoverAction: function (e) {
      // mouseleave
     
    },
    displayNameLeaveAction: function (e) {
      // mouseleave
     
    },

    onCancelClicked: function (e) {
      this.pickedValueIsSelected = true;
    },

    allowEditOnClickReadArea: function (e) {
      var schema = this.model.get("schema");
      if (!schema.isAvailableAttribute) {
          return false;
      }
      var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
      this.dialogOpen = false;
      return canChangeToEditMode || (!this._isDictWidgetEnabled || !this.model.get('data').id);
    },

    className: 'cs-formfield cs-kpo-popup-pickerfield',
    template: template,

    templateHelpers: function () {
      var multiFieldLabel = "",
          isRequired      = this.options.alpacaField && this.options.alpacaField.isRequired(),
          requiredTxt = isRequired ? lang.requiredField : "",
          isReadOnly = this.model && this.model.attributes && this.model.attributes.schema &&
                      this.model.attributes.schema.readonly;
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
        isReadOnly = this.alpacaField.parent.options.readonly;
      }
      var labelName = multiFieldLabel ? multiFieldLabel :
                                        this.model.get('options') && this.model.get('options').label;
      var currentModelData = this.model.get('data');
      if( currentModelData != null && typeof currentModelData === 'object' ) {
        currentModelData = currentModelData.name;
      }
      var displayName      = currentModelData,
          data             = {
            name: displayName,            
            applyFlag: this.options.applyFlag,
            multiFieldLabel: multiFieldLabel,
            ariaRequired: isRequired
          };

      var ret = _.extend(FormFieldView.prototype.templateHelpers.apply(this), data);
      return ret;
    },

    setStateWrite: function (validate, focus, prevState) {
      var that = this;
      var data = (this.mode === 'writeonly') ? this.getEditValue() :
                 ( ( prevState === 'read' ) ? this.model.get('data') : this.getEditValue() );
      this.pickerView.model.set(_.extend(data, {
        display_name: base.formatMemberName(data)
      }));
      this.pickerView.render();
      this.getStatesBehavior()._setStateWrite(validate, focus);
      focus && that.$('.picker-container input').focus().select();
      this.editValue = data;
      return true; // we did all
    },

    isReadyToSave: function () {
      var $dropdown = this.$('.typeahead.binf-dropdown-menu'),
          bRet      = ($dropdown.length === 0 || !$dropdown.is(':visible'));
      return bRet && this.pickedValueIsSelected;
    },

    onItemChange: function (args) {
      this.editValue = args.item.attributes;
      this.pickedValueIsSelected = true;
      if (!!this.getEditableBehavior().showActions) {
        this.getEditableBehavior().showActions(this);
      }
      this.options.isDropDownOpen = false;
      this.trigger('selection:changed');
    },

    getEditValue: function () {
      var fieldValue = this.pickerView.$el.find('input').val();
      if (!fieldValue) {
        this.editValue = {display_name: "", id: null, name: ""};
      }

      if (this.pickedValueIsSelected) {
        this.pickerView.$el.find('input').val(base.formatMemberName(this.editValue));
      }
      return this.editValue;
    },

    _getChangeValue: function () {
      return this.model.get('data').id;
    },

    _keyboardNavigationNotification: function () {
      if (this.options.model && this.options.model.attributes.options &&
          this.options.model.attributes.options.mode === 'create') {
        setTimeout( _.bind( function () {
          var event = $.Event('tab:content:field:changed');
          this.$el.trigger( event );
        }, this ), 300 );
      }
    },

    getDisplayValue: function () {
      return this.getEditValue().name;
    },
    allowEditOnEnter: function() {
        var schema = this.model.get("schema");
        if (!schema.isAvailableAttribute) {
            return false;
        }
        var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
        this.dialogOpen = false;
        return canChangeToEditMode || !this.model.get('data').id;
    },

    onDestroy: function () {
      if (this.pickerView) {
        this.pickerView.destroy();
      }
      if (this.url) {
        URL.revokeObjectURL(this.url);
      }
    },

    _getChangeEventValue: function () {
      var ret = this.getValue().id;
      return ret;
    },

    onKeyPress: function (event) {
      if (event.keyCode === 13) { // enter:13
        event.preventDefault();
        event.stopPropagation();
        if (this.getStatesBehavior().isStateRead() && this.allowEditOnEnter()) {
          this.getEditableBehavior().setViewStateWriteAndEnterEditMode();
        } else if (this.getStatesBehavior().isStateWrite() && this.allowSaveOnEnter()) {
          this.getEditableBehavior().trySetValueAndLeaveEditMode(true, true);
        }
      } else if (event.keyCode === 32) {
        if (this.getStatesBehavior().isStateRead() && this.allowEditOnEnter()) {
          event.preventDefault();
          event.stopPropagation();
          this.getEditableBehavior().setViewStateWriteAndEnterEditMode();
        }
      }
      if (event.keyCode === 13 || event.keyCode === 9 || event.keyCode === 16 ||
          event.keyCode === 113) {
        if (this.alpacaField && this.alpacaField.refreshValidationState) {
          this.alpacaField.refreshValidationState(false);
        }
      } else {
        this.pickedValueIsSelected = false;
      }
      return true; // we handle it
    },

    onKeyDown: function (event) {
      if (event.keyCode === 27) {
        this.dropdownMenuVisible = this.options.isDropDownOpen;
        this.ondictrpickerClose(event);
        event.preventDefault();
      } else if (event.keyCode === 13 || event.keyCode === 32) {
        if ($(event.target).hasClass('view-picker-value-container')) {
          this.clickDisplayNameAction(event);
        }
        if (this.alpacaField) {
          this.alpacaField.keyDown = true;
        }
      }
    },
    onKeyUp: function (event) {
      if (event.keyCode === 13) { // enter:13
        if (this.alpacaField && this.alpacaField.refreshValidationState &&
            !!this.alpacaField.keyDown) {
          this.alpacaField.refreshValidationState(false);
        }
        if (this.alpacaField) {
          this.alpacaField.keyDown = false;
        }
      } else if (event.keyCode === 8 || event.keyCode === 46) {
        if (event.target.value === '') {
          this.pickedValueIsSelected = true;
          if (this.mode === 'writeonly') {
            this.model.attributes.data = "";
          }
          if (!!this.getEditableBehavior().showActions) {
            this.getEditableBehavior().showActions(event);
          }
          this.options.isDropDownOpen = false;
        } else {
          this.pickedValueIsSelected = false;
        }
      } else if (event.keyCode === 27) { //escape:27
        if (this.dropdownMenuVisible) {
          event.preventDefault();
          event.stopPropagation();
        }
        this.dropdownMenuVisible = false;
      }
      this.dictionaryWidgetView = '';
    },

    handleTabKey: function (event) {
      if (!!this.options.isDropDownOpen) {
        this.pickerView.trigger('picker:close', event);
        event.preventDefault();
        event.stopPropagation();
      }
    },
    onMouseDown: function (event) {
      if (($(event.target.parentElement.parentElement).is('.kpo-picker-item, .typeahead') ||
           $(event.target).hasClass('member-info')) &&
          !$(event.target).hasClass("picker-no-results")) {
        this.pickedValueIsSelected = true;
      }
    }
  });

  return PAWDCommonSqlPopUpFieldView;
});
csui.define('pawdattributes/utils/common/contexts/factories/sqlpopupitem/itemfactory',['module', 
  'csui/lib/underscore', 
  'csui/utils/contexts/factories/factory', 
  'csui/utils/contexts/factories/connector',
  'pawdattributes/models/commonpopUpSqlItem'
], function (module, _, ModelFactory, ConnectorFactory, ItemModel) {

  'use strict';

  var ItemModelFactory = ModelFactory.extend({

    propertyPrefix: 'commonSqlPopUpItem',

    constructor: function ItemModelFactory( context, options ) {
      ModelFactory.prototype.constructor.apply(this, arguments);
      
      var connector = context.getObject(ConnectorFactory, options),
          config = module.config();
      var item = new ItemModel(options.attributes, _.defaults({
        connector: connector
      }, config.options));
      this.property = item;
    },

    isFetchable: function () {
      return this.property.isFetchable();
    },

    fetch: function (options) {
      return this.property.fetch(options);
    }

  });

  return ItemModelFactory;

});
csui.define('pawdattributes/form/fields/common/popupsqlpicker/alpcsuicommonpopupsqlfield',[
    'csui/lib/underscore', 
    'csui/lib/jquery', 
    'csui/lib/backbone',
    'csui/lib/marionette', 
    'csui/lib/alpaca/js/alpaca',
    'pawdattributes/form/fields/common/popupsqlpicker/commonpopupsqlfield.view',
    'pawdattributes/utils/common/contexts/factories/sqlpopupitem/itemfactory',
    'i18n!pawdattributes/form/fields/common/popupsqlpicker/picker/nls/picker.lang'
], function (
      _, 
      $, 
      Backbone, 
      Marionette, 
      Alpaca, 
      CommonSqlPopUpFieldView, 
      ItemModelFactory,
      Lang 
  ) {

  Alpaca.Fields.CsuiPAWDCommonSqlPopUpField = Alpaca.Fields.TextField.extend( {

    constructor: function CsuiPAWDCommonSqlPopUpField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },
    lang: Lang,
    getFieldType: function () {
      return 'commonsqlpopup';
    },
    
    _retriveCurrentData: function() {
      var alpCtrl = this.field && this.field.parent().find('.alpaca-control');
      alpCtrl.addClass('alpaca-control-hidden');
      this.fieldModel = this.connector.config.context.getModel(ItemModelFactory, {
        attributes: {
            id: this.data || null
        },
        temporary: true
      });
      var that = this;
      // get specified data
      return this.fieldModel.ensureFetched().done(_.bind(function () {
        that.showField(that.fieldModel.attributes);
        alpCtrl.removeClass('alpaca-control-hidden');
        return that.fieldModel.attributes;
      }));
    },
    postRender: function (callback) {
      this.base(callback);
      if (!!this.data ) {
        this._retriveCurrentData();
      } else {
        var data = {
          id: this.data,
          name: this.options.type_control ? this.options.type_control.name : ''
        };
        this.showField(data);
      }
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
          this.field.attr("hidden",true);
      }
    },

    showField: function (dictionaryData) {

      var data = dictionaryData;
      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement = $(this.field[0]).find('label');

      if (labelElement && labelElement.length == 1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      this.fieldView = new CommonSqlPopUpFieldView({
        context: this.connector.config.context,
        data: data,
        applyFlag: this.options.applyFlag,
        model: new Backbone.Model({
          data: data,
          options: this.options,
          schema: this.schema,
          id: this.id
        }),
        dataId: this.name,
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        },
        id: _.uniqueId(this.id), // wrapper <div>
      });
      this.options.validator = function (callback) {
        callback({
          "status": this.fieldView && this.fieldView.pickedValueIsSelected,
          "message": this.fieldView && this.fieldView.pickedValueIsSelected ? "" : Lang.invalidValue
        });
      };
      var $field = $('<div>').addClass('alpaca-control');
      this.containerItemEl.find(".alpaca-control").replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
      return;
    },

    getValue: function () {
      var retValue = "";
      if (!!this.data && !!this.data.id) { // updated field
        retValue = this.data.id;
      } else if (!!this.data) { // initial value
        retValue = (this.data.id === "" || this.data.id === null) ? "" : this.data;
      }
      return retValue;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      } else {
        this.fieldView.$el.trigger($.Event('field:invalid'));
      }
      return bIsValid;
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    },

    handleValidate: function () {
      return true;
    }
  });

  Alpaca.registerFieldClass("commonsqlpopup", Alpaca.Fields.CsuiPAWDCommonSqlPopUpField);
  return $.alpaca.Fields.CsuiPAWDCommonSqlPopUpField;
});
csui.define('pawdattributes/models/securitytemplate.server.adaptor.mixin',[
    'csui/lib/underscore', 'csui/utils/url'
  ], function (_, Url) {
    'use strict';
    var ServerAdaptorMixin = {
      mixin: function (prototype) {
        return _.extend(prototype, {
          makeServerAdaptor: function (options) {
            return this;
          },
          urlRoot: function () {
            var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
            return Url.combine(apiBase, '/pawdattributes/getSecurityTemplateRecord');
          },
          url: function () {
            var url, id = this.get('id');
            var idClause   = "id=" + id, finalClauses;            
            finalClauses  = Url.combineQueryString( idClause );          
            url = Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
            return url;
          },
  
          parse: function (response) {
            var ret = {};
            if( response.results ) {
              ret = response.results;
            } else {
              ret = response;
            }
            return ret;
          }
        });
      }
    };
    return ServerAdaptorMixin;
  });
  
csui.define('pawdattributes/models/securitiTemplateItem',['csui/lib/backbone',
'csui/models/mixins/resource/resource.mixin',
'pawdattributes/models/securitytemplate.server.adaptor.mixin'
], function ( Backbone, 
              ResourceMixin,
              ServerAdaptorMixin) {
    'use strict';

  var ItemModel = Backbone.Model.extend({
    constructor: function ItemModel( attributes, options) {
      Backbone.Model.prototype.constructor.call(this, attributes, options);
     
      this.makeResource(options)
          .makeServerAdaptor(options);
    },

    clone: function () {
      return new this.constructor(this.attributes, {
        connector: this.connector
      });
    }
  });
  ResourceMixin.mixin(ItemModel.prototype);
  ServerAdaptorMixin.mixin(ItemModel.prototype);

  return ItemModel;
});

csui.define('pawdattributes/form/fields/securitytemplatefield/models/templateitems',[
  'csui/lib/underscore', 
  'csui/lib/backbone',
  'csui/utils/url', 
  'pawdattributes/models/securitiTemplateItem', 
  'csui/models/mixins/resource/resource.mixin'
], function (_, Backbone, Url, ItemModel, ResourceMixin) {
  'use strict';

  var ItemCollection = Backbone.Collection.extend({

    constructor: function ItemCollection(models, options) {

      Backbone.Collection.prototype.constructor.apply(this, arguments);
      this.makeResource(options);
      options || (options = {});
      this.limit = options.limit || 10;
      this.query = options.query || "";
    },

    model: ItemModel,

    clone: function () {
      return new this.constructor(this.models, {
        connector: this.connector,
        limit: this.limit,
        query: this.query
      });
    },

    urlRoot: function () {
      var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
      return Url.combine(apiBase, "pawdattributes/getSecurityTemplates");
    },

    url: function () {
      var limitClause   = "limit=" + this.limit,
          queryClause   = "query=" + encodeURIComponent(this.query),
          finalClauses;
      
      finalClauses  = Url.combineQueryString(limitClause, queryClause );
      return Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
    },

    parse: function (response) {
      if (!_.isEmpty(response.results)) {
        return response.results.data;
      }
      return null;
    }

  });

  ResourceMixin.mixin(ItemCollection.prototype);

  return ItemCollection;
});

csui.define('pawdattributes/form/fields/securitytemplatefield/templatepicker/templatepicker.view',[
    'csui/lib/underscore',
    'csui/utils/contexts/factories/connector',
    'pawdattributes/form/fields/common/popupsqlpicker/picker/picker.view',
    'pawdattributes/models/securitiTemplateItem',
    'pawdattributes/form/fields/securitytemplatefield/models/templateitems',
    'csui/lib/bootstrap3-typeahead',
    'csui/lib/jquery.when.all'
  ], function (   
        _,
        ConnectorFactory,
        CommonSqlPopUpPickerView,
        PickerModel, 
        PickerCollection
    ) {
  
    var TemplatePickerView = CommonSqlPopUpPickerView.extend({
     
      constructor: function TemplatePickerView(options) {
        options || (options = {});
        var connector;
        if (options.collection) {
          connector = options.collection.connector;
        } else {
          if (!options.context) {
            throw new Error('Context is missing in the constructor options');
          }
          connector = options.context.getObject(ConnectorFactory);
          options.collection = new PickerCollection(undefined, {
            connector: connector,
            memberFilter: options.memberFilter,
            expandFields: options.expandFields,
            limit: options.limit,
            comparator: function ( item ) {
              return item.get('name').toLowerCase();
            }
          });
        }
        if (!options.model) {
          options.model = new PickerModel(undefined, {connector: connector});
        }
        CommonSqlPopUpPickerView.apply(this, arguments);
      }
    });
    return TemplatePickerView;
  });
  
csui.define('pawdattributes/form/fields/securitytemplatefield/securitytemplatefield.view',[
  'csui/lib/underscore',
  'csui/utils/base',
  'pawdattributes/form/fields/common/popupsqlpicker/commonpopupsqlfield.view',
  'pawdattributes/form/fields/securitytemplatefield/templatepicker/templatepicker.view',
	'csui/utils/contexts/factories/connector',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function(	
    _, 
    base, 
    CommonSqlPopUpFieldView,
    SecurityTemplatePickerView,
    ConnectorFactory
  ) {         
  var PAWDSecurityTemplateFieldView = CommonSqlPopUpFieldView.extend({

    constructor: function PAWDSecurityTemplateFieldView(options) {
      CommonSqlPopUpFieldView.apply( this, arguments );
      this.connector = this.options.context.getObject(ConnectorFactory);
      this.dropdownMenuVisible = false;
      this.isInPopover = false;
    },

    onRender: function() {

      this.data = this.model.get('data');
      this.editValue = this.data;
      this.curVal = this.editValue;

      this.pickerView = new SecurityTemplatePickerView({
        context: this.options.context,
        prettyScrolling: true,
        limit: 20,
        id: _.uniqueId(this.model.get('id')),
        id_input: this.model.get('id'),
        isRequired: this.options.alpacaField && this.options.alpacaField.isRequired(),
        descriptionId: this.options ? this.options.descriptionId : ''
      });
      this.listenTo(this.pickerView, 'item:change', this.onItemChange);
      this.listenTo(this.pickerView, 'picker:open', this.ondictrpickerOpen);
      this.listenTo(this.pickerView, 'picker:close', this.ondictrpickerClose);
      this.listenTo(this.pickerView, 'render', this.disableField);

      this.pickedValueIsSelected = true;
      this.dialogOpen = false;

      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;

      if (this.data.id && this.data.id !== -3) {
        this.pickerView.model.set(this.data);  // write field
        this._keyboardNavigationNotification();        
      }
      this.pickerView.render();
    },

    className: 'cs-formfield cs-kpo-popup-pickerfield',
    
    setStateWrite: function (validate, focus, prevState) {
      var that = this;
      var data = (this.mode === 'writeonly') ? this.getEditValue() :
                 ( ( prevState === 'read' ) ? this.model.get('data') : this.getEditValue() );
      this.pickerView.model.set(_.extend(data, {
        display_name: base.formatMemberName(data)
      }));
      this.pickerView.render();
      this.getStatesBehavior()._setStateWrite(validate, focus);
      focus && that.$('.picker-container input').focus();//.select();
      this.editValue = data;
      return true; // we did all
    },

    getEditValue: function () {
      var fieldValue = this.pickerView.$el.find('input').val();
      if (!fieldValue) {
        this.editValue = {display_name: "", id: null, name: ""};
      }

      if (this.pickedValueIsSelected) {
        this.pickerView.$el.find('input').val(base.formatMemberName(this.editValue));
      }
      return this.editValue;
    },

    _getChangeValue: function () {
      return this.model.get('data').id;
    },

    getDisplayValue: function () {
      return this.getEditValue().name;
    },

    allowEditOnEnter: function() {
        var schema = this.model.get("schema");
        if (!schema.isAvailableAttribute) {
            return false;
        }
        var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
        this.dialogOpen = false;
        return canChangeToEditMode || !this.model.get('data').id;
    },

    _getChangeEventValue: function () {
      var ret = this.getValue().id;
      return ret;
    }
  });
  return PAWDSecurityTemplateFieldView;
});
csui.define('pawdattributes/utils/contexts/factories/securitytemplateitem',['module', 'csui/lib/underscore', 'csui/lib/backbone',
  'csui/utils/contexts/factories/factory', 
  'csui/utils/contexts/factories/connector',
  'pawdattributes/models/securitiTemplateItem'
], function (module, _, Backbone, ModelFactory, ConnectorFactory, DictItemModel) {
  'use strict';

  var DictItemModelFactory = ModelFactory.extend({

    propertyPrefix: 'dictItem',

    constructor: function DictItemModelFactory( context, options ) {
      ModelFactory.prototype.constructor.apply(this, arguments);
      
      var connector = context.getObject(ConnectorFactory, options),
          config = module.config();
      var dictItem = new DictItemModel(options.attributes, _.defaults({
        connector: connector
      }, config.options));
      this.property = dictItem;
    },

    isFetchable: function () {
      return this.property.isFetchable();
    },

    fetch: function (options) {
      return this.property.fetch(options);
    }

  });

  return DictItemModelFactory;

});
csui.define('pawdattributes/form/fields/securitytemplatefield/alpcsuisecuritytemplatefield',[
    'csui/lib/underscore', 
    'csui/lib/jquery', 
    'csui/lib/backbone',
    'csui/lib/marionette', 
    'csui/lib/alpaca/js/alpaca',
    'pawdattributes/form/fields/securitytemplatefield/securitytemplatefield.view',
    'pawdattributes/utils/contexts/factories/securitytemplateitem',
    'pawdattributes/form/fields/common/popupsqlpicker/alpcsuicommonpopupsqlfield' // for ability inherrit of object
], function ( 
      _, 
      $, 
      Backbone, 
      Marionette, 
      Alpaca, 
      SecurityTemplateFieldView, 
      TemplateItemModelFactory
  ) {

  Alpaca.Fields.CsuiPAWDSecuritiTemplateField = Alpaca.Fields.CsuiPAWDCommonSqlPopUpField.extend({

    constructor: function CsuiPAWDSecuritiTemplateField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'securitytemplate';
    },
    _retriveCurrentData: function() {
      var alpCtrl = this.field && this.field.parent().find('.alpaca-control');
      alpCtrl.addClass('alpaca-control-hidden');
      this.fieldModel = this.connector.config.context.getModel(TemplateItemModelFactory, {
        attributes: {
            id: this.data || null
        },
        temporary: true
      });
      var that = this;
      // get specified data
      return this.fieldModel.ensureFetched().done(_.bind(function () {
        that.showField(that.fieldModel.attributes);
        alpCtrl.removeClass('alpaca-control-hidden');
        return that.fieldModel.attributes;
      }));
    },
    showField: function ( itemsData ) {

      var data = itemsData;
      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement = $(this.field[0]).find('label');

      if (labelElement && labelElement.length == 1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      this.fieldView = new SecurityTemplateFieldView({
        context: this.connector.config.context,
        data: data,
        applyFlag: this.options.applyFlag,
        model: new Backbone.Model({
          data: data,
          options: this.options,
          schema: this.schema,
          id: id // <input type=text
        }),
        dataId: this.name,
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        },
        id: _.uniqueId(this.id), // wrapper <div>
      });
      this.options.validator = function (callback) {
        callback({
          "status": this.fieldView && this.fieldView.pickedValueIsSelected,
          "message": this.fieldView && this.fieldView.pickedValueIsSelected ? "" : this.Lang.invalidValue
        });
      };
      var $field = $('<div>').addClass('alpaca-control');
      this.containerItemEl.find(".alpaca-control").replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
      return;
    }
  });

  Alpaca.registerFieldClass("securitytemplate", Alpaca.Fields.CsuiPAWDSecuritiTemplateField);
  return $.alpaca.Fields.CsuiPAWDSecuritiTemplateField;
});

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdtextareafield/pawdtextareafield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return "maxlength=\""
    + this.escapeExpression(((helper = (helper = helpers.maxLength || (depth0 != null ? depth0.maxLength : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"maxLength","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var stack1;

  return "placeholder=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1), depth0))
    + "\"\r\n              ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return "placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper)))
    + "\"";
},"7":function(depth0,helpers,partials,data) {
    var stack1;

  return "rows=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.rows : stack1), depth0))
    + "\"";
},"9":function(depth0,helpers,partials,data) {
    return "readonly";
},"11":function(depth0,helpers,partials,data) {
    var helper;

  return "name=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\"";
},"13":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaRequired || (depth0 != null ? depth0.ariaRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaRequired","hash":{}}) : helper)))
    + "\"";
},"15":function(depth0,helpers,partials,data) {
    var helper;

  return "data-"
    + this.escapeExpression(((helper = (helper = helpers.fieldId || (depth0 != null ? depth0.fieldId : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"fieldId","hash":{}}) : helper)))
    + "=\""
    + this.escapeExpression(((helper = (helper = helpers.value || (depth0 != null ? depth0.value : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"value","hash":{}}) : helper)))
    + "\" ";
},"17":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{}}) : helper)))
    + "\"";
},"19":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"21":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{}}) : helper)))
    + "\" ";
},"23":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{}}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"25":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(26, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"26":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{}}) : helper)))
    + "\" tabindex=\"0\"></div>\r\n        </div>\r\n";
},"28":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"30":function(depth0,helpers,partials,data) {
    var helper;

  return "              aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{}}) : helper)))
    + "\" data-multi=\"true\"\r\n";
},"32":function(depth0,helpers,partials,data) {
    var helper;

  return "              aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{}}) : helper)))
    + "\"\r\n        ";
},"34":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"csui-ellipsis-area\"><span><span\r\n              class=\"cs-field-textarea-data\">"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper)))
    + "</span></span>\r\n          </span>\r\n";
},"36":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{}}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper)))
    + "</span>\r\n";
},"38":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(39, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"39":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\" role=\"button\" class=\"csui-icon-edit inline-edit-icon icon-edit\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"control-area cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n    <textarea id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "\" class=\"editable cs-no-resize\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.maxLength : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n              "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0)})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.rows : stack1),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(9, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(11, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaRequired : depth0),{"name":"if","hash":{},"fn":this.program(13, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.data : stack1),{"name":"each","hash":{},"fn":this.program(15, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(17, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(19, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(21, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + ">"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper)))
    + "</textarea>\r\n\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(23, data, 0),"inverse":this.program(25, data, 0)})) != null ? stack1 : "")
    + "\r\n  </div>\r\n</div>\r\n\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n      <button title=\""
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper)))
    + "\"\r\n        "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(28, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(30, data, 0),"inverse":this.program(32, data, 0)})) != null ? stack1 : "")
    + ">\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.data !== '' && this.data !== null",{"name":"xif","hash":{},"fn":this.program(34, data, 0),"inverse":this.program(36, data, 0)})) != null ? stack1 : "")
    + "      </button>\r\n\r\n    </div>\r\n    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(38, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "    </div>\r\n    <div tabindex=\"0\" class=\"cs-icon icon-expandArrowDown binf-hidden cs-icon-exp-col\"\r\n         aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.seeMore || (depth0 != null ? depth0.seeMore : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"seeMore","hash":{}}) : helper)))
    + "\" role=\"button\"></div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdtextareafield_pawdtextareafield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/pawdtextareafield/pawdtextareafield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdtextareafield/pawdtextareafield.view',['csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone', 'csui/lib/marionette',
  'csui/controls/form/impl/fields/csformfield.view',  'csui/utils/base', 'csui/controls/form/pub.sub',
  'hbs!pawdattributes/form/impl/fields/pawdtextareafield/pawdtextareafield',
  'i18n!csui/controls/form/impl/nls/lang',
  'css!pawdattributes/form/impl/fields/pawdtextareafield/pawdtextareafield',
  'csui/lib/binf/js/binf'
], function (_, $, Backbone, Marionette, FormFieldView, base, PubSub, template, lang) {
  "use strict";

  var PAWDTextAreaFieldView = FormFieldView.extend({

    constructor: function PAWDTextAreaFieldView(options) {
      FormFieldView.apply(this, arguments);
    },

    ui: {
      writeField: '.cs-field-write textarea',
      readField: '.cs-field-read button',
      moreLink: '.icon-expandArrowDown',
      lessLink: '.icon-expandArrowUp',
      expColLink: '.cs-icon-exp-col',
      ellipsisField: '.csui-ellipsis-area'
    },

    events: {
      'keydown @ui.writeField': 'onKeyDown',
      'keydown @ui.lessLink': 'showLessTextFromKeyboard',
      'keydown @ui.moreLink': 'showMoreTextFromKeyboard',
      'click @ui.moreLink': 'showMoreText',
      'click @ui.lessLink': 'showLessText'
    },

    className: 'cs-formfield cs-textareafield',

    template: template,

    templateHelpers: function () {
      var isReadOnly = this.mode === "readonly",
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength,
          label = "", value = "", isRequired = false, requiredTxt = "", multiFieldLabel = "", readModeAria = "", readModeMultiFieldAria = "";

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }

      if (this.model.get('options')) {
        label = this.model.get('options').label;
      }
      if (this.model.get('data')) {
        value = this.model.get('data');
      } else {
        value = lang.noValue;
      }

      readModeAria = isReadOnly ?
                     _.str.sformat(lang.fieldReadOnlyAria, label, value) + requiredTxt :
                     _.str.sformat(lang.fieldEditAria, label, value) + requiredTxt;

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, value) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, value) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        multiFieldLabel: multiFieldLabel,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        ariaRequired: isRequired,
        maxLength: maxLength,
        seeMore: lang.seeMore
      });
    },

    allowSaveOnEnter: function () {
      return false;
    },

    onRender: function () {
      this._ele = this.$el.find(".cs-field-textarea-data");
      if (this.model.attributes.data && this.model.attributes.data.trim().length !== 0) {
        this._applyEllipses();
      }
      this.ui.writeField.val(this.curVal);
    },

    _applyEllipses: function () {
      if (this._ele && this._ele.height() > 0) {
        var isTextOverflown = this._isTextOverflown(this._ele);
        var txtareaValue = this.$el.find("textarea").val();
        var hasSpace = txtareaValue.indexOf(' ') >= 0;
        var numberOfLineBreaks = (txtareaValue.match(/\n/g) || []).length;
        if (numberOfLineBreaks === 0) {
          if (hasSpace) {
            this.$el.parent().removeClass("cs-field-text-nospace");
          } else {
            this.$el.parent().addClass("cs-field-text-nospace");
          }
        } else {
          this.$el.parent().removeClass("cs-field-text-nospace");
        }

        if (isTextOverflown) {
          this.ui.ellipsisField.parent().addClass("adjustWidth");
            this.$el.closest(".binf-col-sm-9").addClass("cs-text-area-field-width");
            this.ui.expColLink.removeClass("binf-hidden");
            this.ui.expColLink.attr("title", lang.seeMore).attr("aria-label", lang.seeMore).attr(
                "aria-expanded", "false");
        } else {
          this.ui.ellipsisField.addClass("no-ellipsis");
          this.ui.ellipsisField.parent().removeClass("adjustWidth");
        }
      } else {
        var that = this;
        setTimeout(function () {
          that._applyEllipses();
        }, 50); //wait 50 ms, then try again until element is ready with content in DOM
      }
    },

    _isTextOverflown: function (el) {
      if ( base.isMSBrowser() ){
        return  el.outerHeight() > this.$('.csui-ellipsis-area').outerHeight();

      }else {
        return el.height() > this.ui.readField.height();
      }     
      
    },

    showMoreText: function (e) {
      e.preventDefault();
      e.stopPropagation();

      this.$el.closest(".cs-formfield.cs-textareafield").addClass("csui-textareafield-reset");
      this.ui.readField.addClass("csui-textareafield-reset-button");

      this.ui.expColLink
          .removeClass("binf-hidden")
          .removeClass("icon-expandArrowDown")
          .addClass("icon-expandArrowUp");

      this.ui.expColLink.attr("title", lang.seeLess).attr("aria-label", lang.seeLess).attr(
          "aria-expanded", "true");
    },

    showLessTextFromKeyboard: function(e) {
      if(e.keyCode === 13 || e.keyCode === 32) {
       this.showLessText(e);
      }
    },

    showMoreTextFromKeyboard: function(e) {
      if(e.keyCode === 13 || e.keyCode === 32) {
       this.showMoreText(e);
      }
    },

    showLessText: function (e) {
      e.preventDefault();
      e.stopPropagation();

      this.ui.expColLink.removeClass("icon-expandArrowUp").addClass("icon-expandArrowDown");

      this.$el.closest(".cs-formfield.cs-textareafield").removeClass("csui-textareafield-reset");
      this.ui.readField.removeClass("csui-textareafield-reset-button");

      this.ui.expColLink.attr("title", lang.seeMore).attr("aria-label", lang.seeMore).attr(
          "aria-expanded", "false");
    },

    onKeyDown: function (event) {
      if (event.keyCode === 13) { // enter:13
       event.stopPropagation();
      }
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    _beforeTurnsToWriteMode: function () {
      this.$el.closest(".binf-col-sm-9").removeClass("cs-text-area-field-width");

    },

    _beforeTurnsToReadMode: function () {
      this.$el.closest(".binf-col-sm-9").addClass("cs-text-area-field-width");

    }

  });

  return PAWDTextAreaFieldView;

});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdtextareafield/alpcsuipawdtextareafield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawdtextareafield/pawdtextareafield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextAreaFieldView, base) {

  Alpaca.Fields.CsuiPAWDTextAreaField = Alpaca.Fields.TextAreaField.extend({

    constructor: function CsuiPAWDTextAreaField(container, data, options, schema, view, connector, onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'textarea';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {

      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }

      this.fieldView = new TextAreaFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          id: id // <textarea>
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith( $field);
      this.region = new Marionette.Region({ el: $field});
      this.region.show(this.fieldView);

      return;
    },

    setValueAndValidate: function( value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if( validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }

  });

  Alpaca.registerFieldClass('pawdtextarea', Alpaca.Fields.CsuiPAWDTextAreaField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdtextarea', Alpaca.Fields.CsuiPAWDTextAreaField, 'bootstrap-edit-horizontal');
  return $.alpaca.Fields.CsuiPAWDTextAreaField;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdbooleanfield/pawdbooleanfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"3":function(depth0,helpers,partials,data) {
    return " aria-checked=true";
},"5":function(depth0,helpers,partials,data) {
    return "\r\n             aria-checked=false";
},"7":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container binf-hidden\">\r\n        <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{}}) : helper)))
    + "\" tabindex=\"0\"\r\n             data-cstabindex=\"0\"></div>\r\n      </div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-field-write csui-unedited\">\r\n  <div class=\"cs-field-inner\">\r\n    <div class=\"control-area\">\r\n      <input type=\"checkbox\" name=\""
    + this.escapeExpression(((helper = (helper = helpers.checkboxName || (depth0 != null ? depth0.checkboxName : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"checkboxName","hash":{}}) : helper)))
    + "\" aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{}}) : helper)))
    + "\"\r\n            "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n        "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.value : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0)})) != null ? stack1 : "")
    + " id=\""
    + this.escapeExpression(this.lambda((depth0 != null ? depth0.id : depth0), depth0))
    + "\">\r\n    </div>\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.applyFlag : depth0),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdbooleanfield_pawdbooleanfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/pawdbooleanfield/pawdbooleanfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */


csui.define('pawdattributes/form/fields/pawdbooleanfield/pawdbooleanfield.view',[
  'csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone', 'csui/lib/marionette',
  'csui/utils/base',
  'csui/controls/form/impl/fields/csformfield.states.behavior',
  'csui/controls/form/impl/fields/csformfield.view',
  'hbs!pawdattributes/form/impl/fields/pawdbooleanfield/pawdbooleanfield',
  'csui/controls/form/impl/fields/csformfield.editable.behavior',
  'csui/controls/form/impl/array/csformarrayfield.editable.behavior',
  'csui/controls/form/impl/array/csformarrayfield.states.behavior',
  'csui/lib/binf/js/binf-switch',
  'css!pawdattributes/form/impl/fields/pawdbooleanfield/pawdbooleanfield'
], function (_, $, Backbone, Marionette, base, FormFieldStatesBehavior, FormFieldView, itemTemplate,
    FormFieldEditable2Behavior, FormArrayFieldEditable2Behavior, FormArrayFieldStatesBehavior) {

  var PAWDBooleanFieldView = FormFieldView.extend({

    className: 'cs-formfield cs-booleanfield',

    template: itemTemplate,

    templateHelpers: function () {
      var data = {
        value: this.model.get('data'),
        applyFlag: this.model.get("options") && this.model.get("options").applyFlag ?
                   this.model.get("options").applyFlag : false,
        id: this.model && this.model.get('id') ? this.model.get('id') : _.uniqueId("input"),
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        checkboxName: _.uniqueId('csui-checkbox')
      };
      return data;
    },

    ui: {
      flagWriteField: '.cs-field-write input',
      readField: '.cs-field-write input',
      readArea: '.cs-field-write',
      subInputField: '.cs-field-write input'
    },

    events: {
      'click @ui.flagWriteField': 'onClickWriteField',
      'keydown @ui.flagWriteField': 'onWriteFieldKeyDown'
    },

    isBooleanField: true,

    silentRender: true,

    constructor: function PAWDBooleanFieldView(options) {

      options.multiple = (options.multiple) ? true : false;
      if (!!options.model.attributes.options) {
        if (!!options.model.attributes.options.isMultiFieldItem) {
          this.behaviors = _.extend({
            FormFieldEditable: {
              behaviorClass: FormArrayFieldEditable2Behavior
            },
            FormFieldStates: {
              behaviorClass: FormArrayFieldStatesBehavior
            }
          }, this.behaviors);
        } else {
          this.behaviors = _.extend({
            FormFieldEditable: {
              behaviorClass: FormFieldEditable2Behavior
            },
            FormFieldStates: {
              behaviorClass: FormFieldStatesBehavior
            }
          }, this.behaviors);
        }
      }

      this.setMode(options.mode);
      FormFieldView.apply(this, arguments);
      this.listenTo(this.formView, 'request:completed', _.bind(function(){
        if (this.isEventPropageted) {
          this.ui.flagWriteField.binfSwitch('toggleState');
        }
      }, this));
    },

    errorExists: false,

    checkErrorExists: function (event) {
      this.errorExists = false;
      var errEle = $('.cs-form .cs-formfield-invalid');
      if (errEle.length > 0) {
        if (this.$el.parents(".alpaca-container-item").last().find(".binf-has-error").length > 0) {
          this.errorExists = false;
        } else {
          if (this.mode !== "writeonly") {
            errEle.find(":input")[0].focus();
            this.errorExists = true;
          } else {
            this.errorExists = false;
          }
        }
      } else {
        this.errorExists = false;
      }
      return this.errorExists;
    },

    onRender: function () {
      var self    = this,
          checked = !this.model.get('data');
      this.ui.flagWriteField[0].checked = !checked;
      this.ui.flagWriteField.binfSwitch({
        state: checked,
        size: 'mini',
        onText: '&nbsp;',
        offText: '&nbsp;',
        labelText: '&nbsp;',
        disabled: this.alpacaField && this.alpacaField.schema && this.alpacaField.schema.disabled ?
                  true : false,
        readonly: (this.mode === 'readonly'),
        isValidChange: _.bind(function () {
          if (this.mode !== 'writeonly' && document.querySelectorAll('.binf-has-error').length > 0) {
            var errorElement = $($(document.querySelectorAll('.binf-has-error')).find(":input")[0]);
            var errorElementParent = errorElement.parents('.cs-form-set.cs-form-set-container');
            var targetElementParent = this.$el.parents('.cs-form-set.cs-form-set-container');
            if (!errorElementParent.is(targetElementParent)) {
               errorElement.focus();
               return false; // To stop switching
            }
          }
          return true;
        }, this),
        onBeforeChange: _.bind(function(event) {
          var schema = this.model.get("schema");
          if( !schema.isAvailableAttribute ) {
          	  return false;
          }
          if (this.formView && this.formView.isDataUpdating) {
            this.isEventPropageted = true;
            if (!this.formView.options.metadataView.blockingView.$el.is(':visible')) {
              this.formView.options.metadataView.blockActions();
            }
            return false;
          } else {
            this.isEventPropageted = false;
          }
          return true;
        },this),
        onSwitchChange: _.bind(function (event, state) {
          if (this.checkErrorExists()) {
            return false;
          }

          if (!!this.model.get("options") && !!this.model.get("options").isMultiFieldItem) {
            if (this.model.get("options").mode !== "create") {
              if (this.getEditValue() === this.getValue()) {
                this.$el.find('.cs-field-write').addClass('csui-unedited');
              } else {
                this.$el.find('.cs-field-write').removeClass('csui-unedited');
              }
              $(this.ui.readArea).trigger('click');
            } else {
              this.setValue(!state, true);
            }
            this.showApplyAll(event, true);
          } else {
            this.showApplyAll(event, false);
            this.setValue(!state, true);
          }
          this.ui.flagWriteField.focus();
          this.ui.flagWriteField.attr("aria-checked", !state);
          this.ui.flagWriteField[0].checked = !state;
        }, this)
      });
    },

    showApplyAll: function (event, isMultiValue) {
      var applyAllIcon = this.$el.find(".icon-container");
      if (applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon[0].classList.remove("binf-hidden");
        applyAllIcon.removeAttr("data-cstabindex");
        applyAllIcon.removeAttr("tabindex");
      }
      if (isMultiValue) {
        this.getEditableBehavior()._showApplyAll(event);
      } else {
        if (!!this.options.alpaca && this.options.alpaca.options.mode === "create" &&
            this.$el.closest('.csui-general-form').length === 0) {
          var iconEl = this.$(event.target).parents('.cs-field-write').parent().find(
              '.csui-icon.apply-all');
          var displayedApplyButton = this.$el.closest('.cs-metadata-properties').find(
              '.csui-icon.apply-all').not('.binf-hidden');
          displayedApplyButton = displayedApplyButton.filter(
              function (index, applybutton) {
                applybutton = (applybutton !== iconEl[0]) ? applybutton : undefined;
                return applybutton;
              });
          if (!!displayedApplyButton && displayedApplyButton.length > 0) {
            displayedApplyButton['addClass']('binf-hidden');
            displayedApplyButton.parent().addClass('binf-hidden');
            if (!!displayedApplyButton.parent().find('.cs-icon-applied')) {
              displayedApplyButton.parent().find('.cs-icon-applied').remove();
            }
          }
          if (iconEl.parent().hasClass('binf-hidden')) {
            iconEl.parent().removeClass('binf-hidden alpaca-container');
          }
          if (iconEl.hasClass('binf-hidden')) {
            iconEl.removeAttr('style');
            iconEl.removeClass('binf-hidden');
            iconEl.prop('tabindex', "0");
          }
        }
      }
    },
    onClickWriteField: function (event) {
      event.preventDefault();
      event.stopPropagation();
      this.ui.flagWriteField.binfSwitch('toggleState');
    },

    onWriteFieldKeyDown: function (event) {
      if (event.keyCode === 27 && !!this.model.get("options") && this.model.get("options").mode ===
                                                                 "create") {
        var applyAllIcon = this.$el.find(".icon-container");
        if (applyAllIcon.length > 0) {
          applyAllIcon[0].classList.add("binf-hidden");
          applyAllIcon.attr("data-cstabindex", -1);
          applyAllIcon.attr("tabindex", -1);
        }
      }
      if (event.keyCode === 13 || event.keyCode === 32) {
        this.onClickWriteField(event);
        event.preventDefault();
        event.stopPropagation();
      }
    },

    getEditValue: function () {
      var val = this.errorExists ? this.getValue() :
                this.$el.find(".binf-switch").hasClass('binf-switch-off');
      return val;
    },

    setMode: function (mode) {
      var innerMode = mode;
      if (mode !== 'readonly') {
        innerMode = 'write';
      }

      this.mode = innerMode;
      if (this.getStatesBehavior()) {
        this.getStatesBehavior().state = undefined;
      }
      return;
    },

    setStateRead: function (focus) {
      this.ui.flagWriteField.binfSwitch({
        readonly: true
      });
      if (focus) {
        this.ui.flagWriteField.focus();
      }
      return true;
    },

    setStateWrite: function (validate, focus) {
      this.ui.flagWriteField.binfSwitch({
        readonly: false
      });
      this.ui.flagWriteField.focus().focus();
      return true;
    },

    getStatesBehavior: function () {
      var ret;
      if (this._behaviors) {
        ret = this._behaviors[0];
      }
      return ret;
    },
    
    allowEditOnEnter: function () {
        var schema = this.model.get("schema");
        if( !schema.isAvailableAttribute ) {
      	  return false;
        }
        return true;
    },

    allowEditOnClickReadArea: function () {
  	  var schema = this.model.get("schema");
        if( !schema.isAvailableAttribute ) {
      	  return false;
        }
        return true;
    }

  });

  return PAWDBooleanFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdbooleanfield/alpcsuipawdbooleanfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca',
	'pawdattributes/form/fields/pawdbooleanfield/pawdbooleanfield.view', 
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, BooleanFieldView, base) {

  Alpaca.Fields.CsuiPAWDBooleanField = Alpaca.Fields.CheckBoxField.extend({

    constructor: function CsuiPAWDBooleanField(container, data, options, schema, view, connector,
        onError) {
          
      options.multiple = (options.multiple) ? true : false;
      this.base(container, data, options, schema, view, connector, onError);
    },

    setup: function () {
      this.base();
      this.csuiValue = this.data;
      this.setValue(this.data); // currently changes date to configured format
    },

    getFieldType: function () {
      return "checkbox";
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {

      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement   = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }

      
      this.fieldView = new BooleanFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          id: id // <input type="checkbox"
        }),
        id: _.uniqueId(id), // wrapper <div>

        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      this.region = new Marionette.Region({
        el: $(".alpaca-control", this.containerItemEl)
      });
      this.containerItemEl.find(".alpaca-control").empty();
      this.region.show(this.fieldView);

      if (this.options.setRequiredFieldsEditable && this.schema.required) {
        this.fieldView.setStateRead(false);
      }

      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      this.csuiValue = value;
      return true;
    },

    getValue: function () {
      var bRet = this.csuiValue;
      return bRet;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }

  });

  Alpaca.registerFieldClass("pawdcheckbox", Alpaca.Fields.CsuiPAWDBooleanField, 'bootstrap-csui');
  return $.alpaca.Fields.CsuiPAWDBooleanField;
})
;


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/datetimefield/datefield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " step=\""
    + this.escapeExpression(((helper = (helper = helpers.inputStep || (depth0 != null ? depth0.inputStep : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"inputStep","hash":{},"data":data}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var stack1;

  return " size=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1), depth0))
    + "\"";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return " name=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{},"data":data}) : helper)))
    + "\"";
},"7":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaRequired || (depth0 != null ? depth0.ariaRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaRequired","hash":{},"data":data}) : helper)))
    + "\" ";
},"9":function(depth0,helpers,partials,data) {
    var helper;

  return " data-"
    + this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\" ";
},"11":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\" ";
},"13":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{},"data":data}) : helper)))
    + "\" ";
},"15":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{},"data":data}) : helper)))
    + "\" ";
},"17":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{},"data":data}) : helper)))
    + "\" ";
},"19":function(depth0,helpers,partials,data) {
    return "cs-icon-disabled\r\n      ";
},"21":function(depth0,helpers,partials,data) {
    var helper;

  return "\" tabindex=\"0\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.datePickerIconAria || (depth0 != null ? depth0.datePickerIconAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"datePickerIconAria","hash":{},"data":data}) : helper)));
},"23":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"25":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(26, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"26":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{},"data":data}) : helper)))
    + "\" tabindex=\"0\"\r\n               data-cstabindex=\"0\"></div>\r\n        </div>\r\n";
},"28":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"30":function(depth0,helpers,partials,data) {
    var helper;

  return "            aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{},"data":data}) : helper)))
    + "\" data-multi=\"true\"\r\n";
},"32":function(depth0,helpers,partials,data) {
    var helper;

  return "            aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"\r\n";
},"34":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span title=\""
    + this.escapeExpression(((helper = (helper = helpers.readData || (depth0 != null ? depth0.readData : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readData","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.readData || (depth0 != null ? depth0.readData : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readData","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"36":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "          <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + ((stack1 = ((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper))) != null ? stack1 : "")
    + "</span>\r\n";
},"38":function(depth0,helpers,partials,data) {
    return "";
},"40":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(41, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"41":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(42, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"42":function(depth0,helpers,partials,data) {
    var helper;

  return "	      <div class=\"icon-container\">\r\n	        <div class=\"csui-icon-edit inline-edit-icon icon-date_picker1 icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n	      </div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n    <div class=\"binf-input-group csui-datefield-input\">\r\n    <input type=\""
    + this.escapeExpression(((helper = (helper = helpers.inputType || (depth0 != null ? depth0.inputType : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"inputType","hash":{},"data":data}) : helper)))
    + "\" id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{},"data":data}) : helper)))
    + "\" placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholder || (depth0 != null ? depth0.placeholder : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholder","hash":{},"data":data}) : helper)))
    + "\"\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.inputStep : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(5, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaRequired : depth0),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.data : stack1),{"name":"each","hash":{},"fn":this.program(9, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.attributes : stack1),{"name":"each","hash":{},"fn":this.program(11, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      value=\""
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "\"\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(13, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(15, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(17, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "/>\r\n      <span class=\"input-group-\">\r\n          <span tabindex=\"0\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.datePickerIcon || (depth0 != null ? depth0.datePickerIcon : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"datePickerIcon","hash":{},"data":data}) : helper)))
    + "\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.datePickerIcon || (depth0 != null ? depth0.datePickerIcon : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"datePickerIcon","hash":{},"data":data}) : helper)))
    + "\"\r\n                role=\"button\" class=\"icon-date_picker "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.disabled : depth0),{"name":"if","hash":{},"fn":this.program(19, data, 0),"inverse":this.program(21, data, 0),"data":data})) != null ? stack1 : "")
    + "\"></span>\r\n      </span>\r\n    </div>\r\n\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(23, data, 0),"inverse":this.program(25, data, 0),"data":data})) != null ? stack1 : "")
    + "  </div>\r\n</div>\r\n\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n      <button\r\n          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(28, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(30, data, 0),"inverse":this.program(32, data, 0),"data":data})) != null ? stack1 : "")
    + "      >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.readData : depth0),{"name":"if","hash":{},"fn":this.program(34, data, 0),"inverse":this.program(36, data, 0),"data":data})) != null ? stack1 : "")
    + "      </button>\r\n    </div>\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(38, data, 0),"inverse":this.program(40, data, 0),"data":data})) != null ? stack1 : "")
    + "  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
},"useData":true});
Handlebars.registerPartial('pawdattributes_form_impl_fields_datetimefield_datefield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/datetimefield/pawddatetimefield.view',[
        'csui/utils/types/date',
        'csui/controls/form/fields/impl/datebasefield.view',
        'hbs!pawdattributes/form/impl/fields/datetimefield/datefield'
    ],
    function(date, DateBaseFieldView, template) {
        'use strict';
        var PAWDDateTimeFieldView = DateBaseFieldView.extend({
            className: DateBaseFieldView.prototype.className +
                ' cs-datetime',

            format: date.exactDateTimeFormat,
            template: template,

            inputType: 'datetime-local',
            inputStep: '1',

            constructor: function PAWDDateTimeFieldView(options) {
                DateBaseFieldView.apply(this, arguments);
                if (!this.model.get("schema").include_time) {
                    this.inputType = 'date';
                    this.format = date.exactDateFormat;
                }
            },

            allowEditOnEnter: function() {
                var schema = this.model.get("schema");
                if (!schema.isAvailableAttribute) {
                    return false;
                }

                return true;
            },

            allowEditOnClickReadArea: function() {
                var schema = this.model.get("schema");
                if (!schema.isAvailableAttribute) {
                    return false;
                }

                return true;
            },

            getDisplayValue: function() {
                return this.$el.find(':input')[0].value;
            },


            getValue: function() {
                if (!this.model.get("schema").include_time) {
                    var val = this.model.get('data'),
                        uiVal = this._convertFromModelToInput(val), // convert model data containing both date and time to ui format with date only.
                        value = this._convertFromInputToModel(uiVal); // obtain server formatted date value from ui formatted value above.
                    return value;
                } else {
                    return this.model.get('data');
                }
            },

            _convertFromInputToModel: function(value) {
                if (!this.model.get("schema").include_time) {
                    return value ? date.serializeDate(value, undefined, function() {
                        return false;
                    }) : null;
                } else {
                    return value ? date.serializeDateTime(value, undefined, function() {
                        return false;
                    }) : null;
                }
            },

            _convertFromModelToInput: function(value) {
                if (!this.model.get("schema").include_time) {
                    return value ? date.formatExactDate(date.deserializeDate(value)) : '';
                } else {
                    return value ? date.formatExactDateTime(date.deserializeDate(value)) : '';
                }
            }
        });

        return PAWDDateTimeFieldView;
    });
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/datetimefield/alpcsuipawddatetimefield',[
  'csui/lib/underscore', 
  'csui/lib/jquery', 
  'csui/lib/backbone',
  'csui/lib/marionette', 
  'csui/lib/alpaca/js/alpaca', 
  'csui/utils/types/date',
  'pawdattributes/form/fields/datetimefield/pawddatetimefield.view'
], function (_, $, Backbone, Marionette, Alpaca, date, DateTimeFieldView) {
  'use strict';
//Alpaca.Fields.CsuiPAWDDateTimeField = Alpaca.Fields.DateField.extend({
  Alpaca.Fields.CsuiPAWDDateTimeField = Alpaca.Fields.DatetimeField.extend({
    constructor: function CsuiPAWDDateTimeField(container, data, options, schema, view,
        connector, onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement   = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }

      this.fieldView = new DateTimeFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=

        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
    },

    getValue: function () {
      var value = this.base();
      return value ? value : null;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },
    _validateDateFormat: function () {
      var value = this.containerItemEl.find('input').val();
      if (!value && this.isRequired()) {
        return false;
      }
      if( this.schema.include_time ) {
          return !value || date.validateDateTime(value);
      } else {
          return !value || date.validateDate(value);
      }
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    handleValidate: function () {
      var ret = this.base();
      if (!ret) {
        var arrayValidations = this.validation;
        if (this.fieldView.ui.writeField.val() !== "") {
          arrayValidations["notOptional"]["status"] = true;
          arrayValidations["notOptional"]["message"] = "";
          return ret;
        }
        for (var validation in arrayValidations) {
          if (arrayValidations[validation]["status"] === false) {
            if (validation !== "notOptional") {
              arrayValidations[validation]["status"] = true;
              arrayValidations[validation]["message"] = "";
            }
          }
        }
      }
      return ret;
    }
  });

  Alpaca.registerFieldClass("pawddatetime", Alpaca.Fields.CsuiPAWDDateTimeField);
  Alpaca.registerFieldClass("pawddatetime", Alpaca.Fields.CsuiPAWDDateTimeField,
      'bootstrap-csui');
  Alpaca.registerFieldClass("pawddatetime", Alpaca.Fields.CsuiPAWDDateTimeField,
      'bootstrap-edit-horizontal');

  Alpaca.registerDefaultFormatFieldMapping("pawddatetime", "datetime");

  return Alpaca.Fields.CsuiPAWDDateTimeField;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/usergroupfield/models/members',['csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/utils/url', 'csui/models/member', 'csui/models/mixins/resource/resource.mixin'
], function (_, $, Backbone, Url, MemberModel, ResourceMixin) {
  'use strict';

  var MemberCollection = Backbone.Collection.extend({

    constructor: function MemberCollection(models, options) {
      Backbone.Collection.prototype.constructor.apply(this, arguments);

      this.makeResource(options);

      options || (options = {});
      
      this.rootGroupID = options.rootGroupID || null;
      
      this.limit = options.limit || 10;
      this.query = options.query || "";
      this.expandFields = options.expandFields || [];
      if (options.memberFilter && options.memberFilter.type) {
        this.memberType = options.memberFilter.type;
      }
      this.memberType || (this.memberType = [0, 1]);
    },

    model: MemberModel,

    clone: function () {
      return new this.constructor(this.models, {
        connector: this.connector,
        limit: this.limit,
        query: this.query,
        expandFields: _.clone(this.expandFields),
        memberFilter: {type: this.memberType}
      });
    },

    urlRoot: function () {
      var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
      return Url.combine(apiBase, "/kpomembers");
    },

    url: function () {
      var limitClause   = "limit=" + this.limit,
          memberClause  = this.memberType.length &&
                          "where_type=" + this.memberType.join("&where_type=") || "",
          expandClause  = this.expandFields.length &&
                          "expand=properties{" + this.expandFields.join(",") + "}" ||
                          "",

          encodedClause = encodeURIComponent(expandClause),
          queryClause   = "query=" + encodeURIComponent(this.query),
          rootGroupClause = "rootGroupID=" + this.rootGroupID,
          finalClauses;
      if( this.rootGroupID > 1 ) {
          finalClauses  = Url.combineQueryString(limitClause, memberClause, encodedClause, queryClause, rootGroupClause );
      } else {
          finalClauses  = Url.combineQueryString(limitClause, memberClause, encodedClause, queryClause); 
      }
      return Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
    },

    parse: function (response) {
      if (!_.isEmpty(response.results)) {
        _.each(response.results, function (member) {
          member = _.extend(member, member.data.properties);
          delete member.data;
        });
        return response.results;
      }
      return null;
    }

  });

  ResourceMixin.mixin(MemberCollection.prototype);

  return MemberCollection;

});



/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/fields/usergroupfield/userpicker/impl/userpicker',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaLabel || (depth0 != null ? depth0.ariaLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaLabel","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.isRequired || (depth0 != null ? depth0.isRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"isRequired","hash":{}}) : helper)))
    + "\"";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"csui-control-userpicker\" role=\"combobox\" aria-expanded=\"false\" aria-haspopup=\"true\">\r\n  <input id=\""
    + this.escapeExpression(((helper = (helper = helpers.id_input || (depth0 != null ? depth0.id_input : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id_input","hash":{}}) : helper)))
    + "\" class=\"typeahead binf-form-control cs-search\" type=\"text\"\r\n         aria-autocomplete=\"list\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaLabel : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isRequired : depth0),{"name":"if","hash":{},"fn":this.program(5, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + " placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholder || (depth0 != null ? depth0.placeholder : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholder","hash":{}}) : helper)))
    + "\"\r\n         aria-expanded=\"false\" role=\"combobox\">\r\n  <div class=\"typeahead cs-search-clear csui-icon formfield_clear\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\"\r\n       aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\" style=\"\" tabindex=\"0\"></div>\r\n  <div class=\"typeahead cs-search-icon icon-sv-search\"></div>\r\n</div>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_fields_usergroupfield_userpicker_impl_userpicker', t);
return t;
});
/* END_TEMPLATE */
;

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/fields/usergroupfield/userpicker/impl/empty.results',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<li class=\"csui-user-picker-no-results\">\r\n  "
    + this.escapeExpression(((helper = (helper = helpers.noresultsfound || (depth0 != null ? depth0.noresultsfound : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noresultsfound","hash":{}}) : helper)))
    + "\r\n</li>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_fields_usergroupfield_userpicker_impl_empty.results', t);
return t;
});
/* END_TEMPLATE */
;


csui.define('css!pawdattributes/form/fields/usergroupfield/userpicker/impl/userpicker',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/usergroupfield/userpicker/userpicker.view',[
  'module',
  'csui/lib/underscore',
  'csui/lib/jquery',
  'csui/lib/marionette',
  'csui/utils/base',
  'csui/utils/url',
  'csui/utils/contexts/factories/connector',
  'csui/models/member',
  'pawdattributes/form/fields/usergroupfield/models/members',
  'csui/behaviors/keyboard.navigation/tabable.region.behavior',
  'csui/controls/userpicker/impl/user.view',
  'csui/controls/userpicker/impl/user.view',
  'i18n!csui/controls/userpicker/nls/userpicker.lang',
  'hbs!pawdattributes/form/fields/usergroupfield/userpicker/impl/userpicker',
  'hbs!pawdattributes/form/fields/usergroupfield/userpicker/impl/empty.results',
  'csui-ext!csui/controls/userpicker/userpicker.view',
  'css!pawdattributes/form/fields/usergroupfield/userpicker/impl/userpicker',
  'csui/lib/bootstrap3-typeahead',
  'csui/lib/jquery.when.all'
], function (module, _, $, Marionette, Base, Url, ConnectorFactory, MemberModel, MemberCollection,
    TabableRegionBehavior, UserView,
    GroupView, lang, template, emptyTemplate, extensionView) {

  var UserPickerView = Marionette.LayoutView.extend({

    template: template,

    templateHelpers: function () {
      var id2Use = this.options.id_input && this.options.id_input.length > 0 ?
                   this.options.id_input : _.uniqueId('csui-userpicker-input');
      return {
        placeholder: this.options.placeholder,
        id_input: id2Use,
        ariaLabel: this.options.ariaLabel ? this.options.ariaLabel : this.options.placeholder,
        idBtnDescription: this.options.descriptionId,
        clearValue: lang.clearValue,
        isRequired: this.options.isRequired
      };
    },

    ui: {
      userpicker: 'div.csui-control-userpicker',
      searchbox: 'input.typeahead',
      searchicon: '.typeahead.cs-search-icon',
      searchclear: '.typeahead.cs-search-clear'
    },

    behaviors: function () {
      return {
        TabableRegionBehavior: {
          behaviorClass: TabableRegionBehavior
        }
      };
    },

    currentlyFocusedElement: function (options) {
      if (!!this.ui.searchclear && $(this.ui.searchclear).is(':visible') && options &&
          options.shiftKey) {
        return this.ui.searchclear;
      } else {
        return this.ui.searchbox;
      }
    },

    triggers: {
      'click @ui.searchbox': 'click',
      'click @ui.searchicon': 'click'
    },

    events: {
      'keyup @ui.searchbox': 'onKeyUp',
      'keydown @ui.searchbox': 'onKeyDown',
      'click @ui.searchclear': 'onClickClear',
      'keydown @ui.searchclear': 'onClickClear',
      'dragstart .typeahead.binf-dropdown-menu li > a': 'onDragMember'
    },

    constructor: function UserPickerView(options) {
      options || (options = {});
      (options.placeholder !== undefined) || (options.placeholder = lang.placeholderDefault);
      options.clearOnSelect || (options.clearOnSelect = false);
      options.items || (options.items = 'all');
      options.delay || (options.delay = 200);
      options.expandFields || (options.expandFields = ['group_id', 'leader_id']);
      options.userView || (options.userView = UserView);
      options.groupView || (options.groupView = GroupView);
      options.disabledMessage || (options.disabledMessage = '');
      options.prettyScrolling || (options.prettyScrolling = false);
      var connector;
      if (options.collection) {
        connector = options.collection.connector;
      } else {
        if (!options.context) {
          throw new Error('Context is missing in the constructor options');
        }
        connector = options.context.getObject(ConnectorFactory);
        options.collection = new MemberCollection(undefined, {
          connector: connector,
          memberFilter: options.memberFilter,
          expandFields: options.expandFields,
          limit: options.limit,
          rootGroupID: options.rootGroupID,
          comparator: function (item) {
            return item.get('name_formatted').toLowerCase();
          }
        });
      }
      if (!options.model) {
        options.model = new MemberModel(undefined, {connector: connector});
      }
      Marionette.LayoutView.prototype.constructor.call(this, options);
    },

    onRender: function () {
      var that = this;
      $(this.ui.searchicon).on("click", _.bind(this.onClickIcon, this));
      var typeaheadOptions = {
        items: this.options.items,
        delay: this.options.delay,
        collection: this.collection,
        autoSelect: false,
        matcher: this._matchMembers,
        sorter: this._sortMembers,
        source: _.bind(this._retrieveMembers, this),
        displayText: _.bind(this._retrieveDisplayText, this),
        highlighter: _.bind(this._renderHighlighter, this),
        afterSelect: _.bind(this._afterSelect, this),
        nextHighlighter: _.bind(this._nextHighlighter, this),
        accessibility: _.bind(this._accessibility, this),
        currentHighlighter: _.bind(this._currentHighlighter, this),
        prettyScrolling: this.options.prettyScrolling,
        appendTo: this.ui.userpicker,
        handleNoResults: true,
        emptyTemplate: emptyTemplate({"noresultsfound": lang.noResults}),
        beforeShow: this._beforePositioning,
        afterShow: _.bind(this._positionContainer, this)
      };
      if (this.options.scrollContainerHeight) {
        typeaheadOptions.scrollContainerHeight = this.options.scrollContainerHeight;
      }
      this.ui.searchbox.typeahead(typeaheadOptions);
      if (this.model.get('id')) {
        this.ui.searchbox.val(Base.formatMemberName(this.model));
      }
      this.updateStyles();
    },

    onKeyUp: function (e) {
      this.updateStyles();
      if (this.ui.searchbox.val() === "") {
        this.trigger('item:clear');
        this.ui.searchbox.removeAttr('aria-activedescendant');
      }
    },

    onClickIcon: function () {
      if (!this.context || !this.context.$scrollContainer.is(":visible")) {
        this.ui.searchbox.typeahead('lookup');
        this.ui.searchbox.focus();
      }
    },

    onKeyDown: function (e) {
      if (e.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
        if (e.shiftKey) {
          this.updateStyles();
          this.ui.searchbox.typeahead('hide');
        } else {
          e.preventDefault();
          e.stopPropagation();
          this.ui.searchclear.focus();
        }
      }
    },

    onClickClear: function (event) {
      if (event.type === "click" || event.keyCode === 13) {
        this.ui.searchbox.val('');
        this.updateStyles();
        this.trigger('item:clear');
        this.ui.searchbox.removeAttr('aria-activedescendant');
        this.ui.searchbox.typeahead('hide');
        this.ui.searchbox.focus();
      } else if (event.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
        if (event.shiftKey) {
          event.preventDefault();
          event.stopPropagation();
          this.ui.searchbox.focus();
        } else {
          this.updateStyles();
          this.ui.searchbox.typeahead('hide');
        }
      }
    },

    onDragMember: function (e) {
      return false;
    },
    updateStyles: function () {
      var clear = this.ui.searchbox.val() && this.ui.searchbox.val().length > 0;
      this.ui.searchclear.css({
        'display': clear ? '' : 'none'
      });
    },
    _retrieveMembers: function (query) {
      var self = this;
      self.collection.query = query;
      return self.collection
          .fetch()
          .then(function () {
            if (typeof self.options.onRetrieveMembers === 'function') {
              self.options.onRetrieveMembers({
                collection: self.collection
              });
            }
            if (self.options.widgetoptions && self.options.widgetoptions.collection &&
                self.options.widgetoptions.collection.extraMemberModels &&
                self.options.widgetoptions.collection.extraMemberModels.length) {
                var filteredModels = _.filter(self.options.widgetoptions.collection.extraMemberModels, function (model) {
                  return self.options.collection.comparator(model)
                    .indexOf(query.toLowerCase()) !== -1;
                });
                self.collection.add(filteredModels);
            }
            return self.collection.models;
          });
    },

    _retrieveDisplayText: function (item) {
      return item.get('name');
    },

    _renderHighlighter: function (item) {
      var model      = this.collection.findWhere({name: item}),
          MemberView = {};
      MemberView = (model.get('type') === 0) ? this.options.userView :
                   (extensionView ? extensionView[0] : this.options.groupView);

      var view = new MemberView({
        model: model,
        connector: this.collection.connector,
        disabledMessage: this.options.disabledMessage,
        lightWeight: this.options.lightWeight
      });
      return view.render().el;
    },

    _matchMembers: function (item) {
      return true;
    },

    _sortMembers: function (items) {
      return items;
    },

    _afterSelect: function (item) {
      var val = this.options.clearOnSelect ? '' : Base.formatMemberName(item);
      this.ui.searchbox.val(val);
      this.updateStyles();
      this.options.userView.userPicked = true;
      this.trigger('item:change', {item: item});
    },
    _currentHighlighter: function (item) {
      return;
    },
    _nextHighlighter: function (item) {
      return;
    },

    _accessibility: function (item) {
      this.ui.searchbox.attr('aria-activedescendant', item.attr("id"));
      return;
    },

    _beforePositioning: function (context) {  //prevent the visiblity of position adjustment
      var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                           '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
      var form = context.$element.closest(scrollSelector);
      if (form.length > 0) {
        if (context.$appendTo) {
          context.$appendTo.addClass('csui-transparent');
        }
      }
    },

    _positionContainer: function (context) {
      var placeVertical = '', controlTop = 0, formTop = 0, formHeight = 0;
      var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                           '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
      var form = context.$element.closest(scrollSelector);
      var contextHeight = context.$scrollContainer.children(
          'ul.typeahead.binf-dropdown-menu').height();

      var that = this;
      that.context = context;
      form = form.length > 0 ? form : context.$element.closest('.alpaca-field');
      context.$element.addClass('cs-userfield-height');
      if (form.length > 0) {
        formTop = form.offset().top;
        formHeight = form.height();
        controlTop = context.$element.offset().top;
        if (formTop < 0) {
          formTop = -1 * formTop;
        }

        if ((controlTop - formTop) > (formHeight + formTop - controlTop)) {
          if (controlTop > 0 && context.$scrollContainer.height() >
                                controlTop - form.offset().top) {
            context.$element.css("overflow", "hidden");
            context.$element.perfectScrollbar({suppressScrollX: true});
          }
        }

        if (contextHeight < 450) {
          context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').append($("<div" +
                                                                                        " class='picker-spacer'>spacer</div>"));
        }
        context.$scrollContainer.css("height", "auto");
        setTimeout(function () {
          context.$scrollContainer.scrollTop(0);
          context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').find(
              ".picker-spacer").remove();

          var inputEle = context.$element;
          Base.adjustDropDownField(inputEle, context.$scrollContainer, true, that,
              that.hideUserPicker, context.$scrollContainer);

          context.$scrollContainer.perfectScrollbar("update");
          if (context.$appendTo) {
            context.$appendTo.removeClass('csui-transparent');
          }
          that.trigger("userpicker:open");
          that.ui.searchbox.attr("aria-expanded", true);
          that.ui.searchbox.attr('aria-owns', 'user-picker-ul');
        }, 0);
      }
    },

    hideUserPicker: function (view) {
      view.context.$scrollContainer.hide();
      view.trigger("userpicker:close");
      view.ui.searchbox.attr("aria-expanded", false);
    }
  });

  return UserPickerView;

});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/usergroupfield/pawdusergroupfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{}}) : helper)))
    + "\"";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{}}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"7":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.applyFlag : stack1),{"name":"if","hash":{},"fn":this.program(8, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"8":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{}}) : helper)))
    + "\" tabindex=\"0\"\r\n               data-cstabindex=\"0\"></div>\r\n        </div>\r\n";
},"10":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "          <div class=\"cs-field-read-content\"\r\n            tabindex=\"0\" data-cstabindex=\"0\"\r\n               aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.userEditAria || (depth0 != null ? depth0.userEditAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"userEditAria","hash":{}}) : helper)))
    + "\">\r\n            <!--<img class=\"user-photo binf-img-circle binf-hidden\" src=\""
    + this.escapeExpression(((helper = (helper = helpers.url || (depth0 != null ? depth0.url : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"url","hash":{}}) : helper)))
    + "\" alt=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\">-->\r\n            <span style=\"text-align:center;\" class=\"user-default-image csui-icon image_group_placeholder binf-hidden\"></span>\r\n            <span style=\"text-align:center;\" class=\"user-default-image csui-icon image_user_placeholder\">"
    + this.escapeExpression(((helper = (helper = helpers.initials || (depth0 != null ? depth0.initials : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"initials","hash":{}}) : helper)))
    + "</span>\r\n            <div class=\"cs-name\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isTouch : depth0),{"name":"if","hash":{},"fn":this.program(11, data, 0),"inverse":this.program(13, data, 0)})) != null ? stack1 : "")
    + "            </div>\r\n          </div>\r\n";
},"11":function(depth0,helpers,partials,data) {
    var helper;

  return "                <div class=\"esoc-user-container cs-user-container-no-hover esoc-user-mini-profile\">\r\n                  "
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\r\n                </div>\r\n";
},"13":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "                <a href=\"javascript:void(0);\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{}}) : helper)))
    + "\"\r\n                   class=\"esoc-user-container cs-user-container-no-hover esoc-user-mini-profile\"\r\n                   data-binf-original-title=\"\" data-cstabindex=\"0\"\r\n                  "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isGroup : depth0),{"name":"if","hash":{},"fn":this.program(14, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + ">\r\n                  "
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\r\n                </a>\r\n";
},"14":function(depth0,helpers,partials,data) {
    var helper;

  return " title=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\" ";
},"16":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "          <div class=\"cs-field-read-content placeholder\" role=\"button\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{}}) : helper)))
    + "\"\r\n            tabindex=\"0\" data-cstabindex=\"0\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.noName || (depth0 != null ? depth0.noName : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noName","hash":{}}) : helper)))
    + "\">\r\n            "
    + ((stack1 = ((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n          </div>\r\n";
},"18":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(19, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"19":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n    <div class=\"picker-container\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "></div>\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(5, data, 0),"inverse":this.program(7, data, 0)})) != null ? stack1 : "")
    + "\r\n  </div>\r\n</div>\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n      <div>\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(10, data, 0),"inverse":this.program(16, data, 0)})) != null ? stack1 : "")
    + "      </div>\r\n    </div>\r\n    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(18, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>\r\n\r\n\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_usergroupfield_pawdusergroupfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/usergroupfield/pawdusergroupfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */


csui.define('pawdattributes/form/fields/usergroupfield/pawdusergroupfield.view',[
  'require', 'csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/lib/marionette',
  'csui/utils/contexts/factories/connector',
  'csui/utils/base',
  'csui/utils/url',
  'csui/lib/numeral',
  'csui/lib/handlebars',
  'csui/controls/form/impl/fields/csformfield.view',
  'pawdattributes/form/fields/usergroupfield/userpicker/userpicker.view',
  'csui/utils/user.avatar.color',
  'hbs!pawdattributes/form/impl/fields/usergroupfield/pawdusergroupfield',
  'i18n!csui/controls/form/impl/nls/lang',
  'css!pawdattributes/form/impl/fields/usergroupfield/pawdusergroupfield',
  'csui/lib/jquery.binary.ajax'
], function (require, _, $, Backbone, Marionette, ConnectorFactory, base, Url, numeral,
    Handlebars, FormFieldView, UserPickerView, UserAvatarColor, itemTemplate, lang) {

  var UserFieldView = FormFieldView.extend({

    constructor: function UserFieldView(options) {
      FormFieldView.apply(this, arguments);

      this.connector = this.options.context.getObject(ConnectorFactory);
      this.dropdownMenuVisible = false;
    },

    ui: {
      readField: '.cs-field-read-content', // There is no button input class in hbs
      readFieldInner: '.cs-field-read-inner',
      pickerContainer: '.picker-container',
      writeField: '.picker-container input',
      readArea: '.cs-field-read',
      personalizedImage: '.user-photo',
      personalizedDefaultImage: '.user-default-image',
      defaultUserImage: '.image_user_placeholder',
      defaultGroupImage: '.image_group_placeholder',
      membername: '.esoc-user-container',
      cancelIcon: '.edit-cancel',
      readContentArea: '.cs-field-read-content',
      userDisplayName: '.cs-name .esoc-user-container'
    },

    events: function () {
      var ret = base.isTouchBrowser() ? {} : {
        'mouseover @ui.personalizedImage': 'showMiniProfilePopup',
        'mouseover @ui.personalizedDefaultImage': 'showMiniProfilePopup',
        'mouseover @ui.userDisplayName': 'showMiniProfilePopup',
        'mouseleave @ui.personalizedImage': 'removeUnderline',
        'mouseleave @ui.personalizedDefaultImage': 'removeUnderline',
        'mouseleave @ui.userDisplayName': 'removeUnderline',
        'focusout @ui.userDisplayName': 'removeUnderline',
        'click @ui.userDisplayName': 'showUserProfileDialog'
      };

      if (base.isTouchBrowser() && !!this.model.get("schema").readonly) {
        _.extend(ret, {
          'click @ui.userDisplayName': 'showUserProfileDialog'
        });
      }

      _.extend(ret, {
        'click @ui.personalizedImage': 'showUserProfileDialog',
        'click @ui.personalizedDefaultImage': 'showUserProfileDialog',
        'keyup': 'onKeyUp',
        'keydown': 'onKeyDown',
        'click @ui.cancelIcon': 'onCancelClicked',
        'focusout @ui.writeField': 'onFocusOutWrite',
        'mousedown': 'onMouseDown'
      });

      return ret;
    },

    onRender: function () {

      this.data = this.model.get('data');
      this.editValue = this.data;
      this.curVal = this.editValue;
      this.onlyUsers = this.model.get("schema").type === "otcs_user_picker";
      this.placeHolderText = (this.options.alpacaField &&
                              this.options.alpacaField.schema.disabled) ?
                             lang.noValueSet :
                             (this.alpacaField && this.alpacaField.schema &&
                              !!this.alpacaField.schema.placeholder) ?
                             this.alpacaField.schema.placeholder :
                             (this.onlyUsers ? lang.alpacaPlaceholderOTUserPicker :
                              lang.alpacaPlaceholderOTUserGroupPicker) || '';

      var memberFilter = this.onlyUsers ? [0] : [0, 1];
      if (this.options.alpaca) {
        var typeControl = this.options.alpaca.options.type_control;
        if (_.has(typeControl, this.data.id)) {
          typeControl = this.options.alpaca.options.type_control[this.data.id];
        } else if (_.has(typeControl, '?')) {
          typeControl = this.options.alpaca.options.type_control['?'];
        }

        if (typeControl) {
          if (_.has(typeControl, 'parameters')) {
            memberFilter = typeControl.parameters.select_types;
          }
        }
      }

      var ariaLabel = "";
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        ariaLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                    this.alpacaField.parent.options.label : "";
      } else if (this.alpacaField && this.alpacaField.options) {
        ariaLabel = this.alpacaField.options.label ? this.alpacaField.options.label : "";
      }
      
      var selectGroupID = this.model.get("schema").SelectGroup;
      
      this.pickerView = new UserPickerView({
        context: this.options.context,
        memberFilter: {
          type: memberFilter
        },
        placeholder: this.placeHolderText,
        prettyScrolling: true,
        limit: 20,
        
        // only attribute userOfGroup ( selectGroupID <boolean or integer>)
        rootGroupID: ( null || ( selectGroupID > 1 ) ? selectGroupID : null ),
        
        id: _.uniqueId(this.model.get('id')),
        id_input: this.model.get('id'),
        ariaLabel: ariaLabel,
        isRequired: this.options.alpacaField && this.options.alpacaField.isRequired(),
        descriptionId: this.options ? this.options.descriptionId : ''
      });
      this.listenTo(this.pickerView, 'item:change', this.onItemChange);
      this.listenTo(this.pickerView, 'userpicker:open', this.onUserPickerOpen);
      this.listenTo(this.pickerView, 'userpicker:close', this.onUserPickerClose);
      this.listenTo(this.pickerView, 'render', this.disableField);
      this._isUserWidgetEnabled = false;

      this.isGroup = (this.data.type === 1);
      this.userPicked = true;
      this.dialogOpen = false;

      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;

      if (this.data.id && this.data.id !== -3) {
        this.pickerView.model.set(this.data);  // write field

        this._keyboardNavigationNotification();
        this._setDefaultProfilePicture();
        if (!this.isGroup && this.data.photo_url !== null) {
          var photoUrl = this.data.photo_url,
              that     = this;
          this._resolvePhoto(photoUrl).done(
              _.bind(function (photo) {
                that.url = URL.createObjectURL(photo);
                that.ui.personalizedImage.attr("src", that.url);
                that.ui.personalizedImage.addClass("esoc-userprofile-img-" + that.data.id);
                that.ui.defaultUserImage.addClass('binf-hidden');
                that.ui.defaultGroupImage.addClass('binf-hidden');
                that.ui.personalizedImage.removeClass('binf-hidden');
              })
          );
        }

      }
      this.pickerView.render();
    },

    disableField: function (e) {
      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;
      this.trigger("disable:field");
    },

    onUserPickerOpen: function (e) {
      this.options.isDropDownOpen = true;
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode');
      if (!!scrollableCols && !scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.addClass('csui-dropdown-open');
      }
      if (!!this.getEditableBehavior().hideActions) {
        this.getEditableBehavior().hideActions(e);
      }
    },

    onUserPickerClose: function (e) {
      this.options.isDropDownOpen = false;
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode');
      if (!!scrollableCols && scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.removeClass('csui-dropdown-open');
      }
      if (!!this.getEditableBehavior().showActions) {
        this.getEditableBehavior().showActions(e);
      }
    },

    removeUnderline: function (e) {
      if (!!this.isGroup || this.data.id === -3) {
        return;
      }
      this.ui.personalizedImage.removeClass("cs-user-photo-hover");
      this.ui.personalizedDefaultImage.removeClass("cs-user-photo-hover");
      this.ui.membername.removeClass("cs-user-container-hover").addClass(
          "cs-user-container-no-hover");
    },

    showUserProfileDialog: function (e) {
      if (!!this.isGroup || this.data.id === -3 || this.options.isInPopover) {
        return;
      } else {
        e.preventDefault();
        e.stopPropagation();
        if (this.userWidgetView) {
          this.dialogOpen = true;
          this.ui.personalizedImage.addClass("cs-user-photo-hover");
          this.ui.personalizedDefaultImage.addClass("cs-user-photo-hover");
          this.ui.membername.removeClass("cs-user-container-no-hover").addClass(
              "cs-user-container-hover");
          $('.esoc-mini-profile-popover').binf_popover('hide');

          this.userWidgetView.showUserProfileDialog(e);
        } else {
          this.setUserWidget('showUserProfileDialog', e);
        }
      }

    },

    showMiniProfilePopup: function (e) {
      this.options.isInPopover = this.$el.closest('.csui-colout-formitems').length > 0;
      if (!!this.isGroup || this.data.id === -3 || this.options.isInPopover) {
        return;
      } else {
        if (this.userWidgetView) {
          this.ui.personalizedImage.addClass("cs-user-photo-hover");
          this.ui.personalizedDefaultImage.addClass("cs-user-photo-hover");
          this.ui.membername.removeClass("cs-user-container-no-hover").addClass(
              "cs-user-container-hover");
          this.userWidgetView.showMiniProfilePopup(e);
        } else {
          this.setUserWidget('showMiniProfilePopup', e);
        }
      }
    },

    setUserWidget: function (methodName, e) {
      var esocUserMiniProfileEle = this.$el.find('.esoc-user-mini-profile');
      csui.require(['esoc/controls/userwidget/userwidget.view'], _.bind(function (e, UserWidgetView) {
        this.userWidgetView = new UserWidgetView({
          userid: this.data.id,
          context: this.options.context,
          baseElement: this.ui.membername,
          showUserProfileLink: true,
          showMiniProfile: true,
          loggedUserId: this.data.id,
          connector: this.connector
        });
        clearTimeout(this.userWidgetView.profileTimer);
        var profileTimer = setTimeout(_.bind(function () {
          esocUserMiniProfileEle.binf_popover('show');
          this[methodName](e);
        }, this, e), 500);
        this.userWidgetView.profileTimer = profileTimer;
        this[methodName](e);
      }, this, e));
    },
    onCancelClicked: function (e) {
      this.userPicked = true;
    },

    allowEditOnClickReadArea: function (e) {
      var schema = this.model.get("schema");
      if (!schema.isAvailableAttribute) {
          return false;
      }
      var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
      this.dialogOpen = false;
      return canChangeToEditMode || (!this._isUserWidgetEnabled || !this.model.get('data').id);
    },

    className: 'cs-formfield cs-userfield',
    template: itemTemplate,

    templateHelpers: function () {
      var multiFieldLabel = "",
          isRequired      = this.options.alpacaField && this.options.alpacaField.isRequired(),
          requiredTxt     = "",
          labelName       = "",
          isReadOnly      = false,
          noName          = "";

      requiredTxt = isRequired ? lang.requiredField : "";
      isReadOnly = this.model && this.model.attributes && this.model.attributes.schema &&
                   this.model.attributes.schema.readonly;
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
        isReadOnly = this.alpacaField.parent.options.readonly;
      }
      labelName = multiFieldLabel ? multiFieldLabel :
                  this.model.get('options') && this.model.get('options').label;
      var currentModelData = this.model.get('data'),
          displayName      = currentModelData.id === -3 ? lang.noOwner :
                             (currentModelData.display_name || currentModelData.name_formatted),
          displayName2Use  = displayName ? displayName : lang.noValue,
          userEditAria     = _.str.sformat(lang.fieldEditAria, labelName, displayName2Use) +
                             requiredTxt,
          readModeAria     = displayName ?
                             _.str.sformat(lang.userFieldReadOnlyAria, labelName, displayName2Use) +
                             requiredTxt : _.str.sformat(lang.emptyUserFieldReadOnlyAria, labelName,
              displayName2Use) +
                                           requiredTxt,
          data             = {
            name: displayName,
            isGroup: (currentModelData.type === 1),
            isTouch: base.isTouchBrowser(),
            idBtnLabel: this.options.labelId,
            applyFlag: this.options.applyFlag,
            multiFieldLabel: multiFieldLabel,
            readModeAria: readModeAria,
            userEditAria: isReadOnly ? readModeAria : userEditAria,
            noName: isReadOnly ? readModeAria : userEditAria,
            ariaRequired: isRequired
          };

      var ret = _.extend(FormFieldView.prototype.templateHelpers.apply(this), data);
      return ret;
    },

    setStateWrite: function (validate, focus, prevState) {
      var that = this;
      var data = (this.mode === 'writeonly') ? this.getEditValue() :
                 ( ( prevState === 'read' ) ? this.model.get('data') : this.getEditValue() );
      this.pickerView.model.set(_.extend(data, {
        display_name: base.formatMemberName(data)
      }));
      this.pickerView.render();
      this.getStatesBehavior()._setStateWrite(validate, focus);
      focus && that.$('.picker-container input').focus().select();
      this.editValue = data;
      return true; // we did all
    },

    isReadyToSave: function () {
      var $dropdown = this.$('.typeahead.binf-dropdown-menu'),
          bRet      = ($dropdown.length === 0 || !$dropdown.is(':visible'));
      return bRet && this.userPicked;
    },

    onItemChange: function (args) {
      this.editValue = args.item.attributes;
      this.userPicked = true;
      if (!!this.getEditableBehavior().showActions) {
        this.getEditableBehavior().showActions(this);
      }
      this.options.isDropDownOpen = false;
      this.trigger('selection:changed');
    },

    getEditValue: function () {
      var fieldValue = this.pickerView.$el.find('input').val();
      if (!fieldValue) {
        this.editValue = {display_name: "", id: null, name: ""};
      }

      if (this.userPicked) {
        this.pickerView.$el.find('input').val(base.formatMemberName(this.editValue));
      }
      return this.editValue;
    },

    _getChangeValue: function () {
      return this.model.get('data').id;
    },

    _keyboardNavigationNotification: function () {
      if (this.options.model && this.options.model.attributes.options &&
          this.options.model.attributes.options.mode === 'create') {
        setTimeout(_.bind(function () {
          var event = $.Event('tab:content:field:changed');
          this.$el.trigger(event);
        }, this), 300);
      }
    },

    _setDefaultProfilePicture: function () {
      this.ui.personalizedImage.attr("src",
          "data:image/gif;base64,R0lGODlhAQABAIAAAAUEBAAAACwAAAAAAQABAAACAkQBADs=");
      this.ui.personalizedImage.addClass("esoc-userprofile-img-" + this.data.id);
      this.ui.defaultUserImage.addClass("esoc-user-default-avatar-" + this.data.id);
      if(this.ui.defaultUserImage.length && this.ui.defaultUserImage[0]) {
        this.ui.defaultUserImage[0].innerText = this.options.model.attributes.data.initials;
      }
      var userbackgroundcolor = UserAvatarColor.getUserAvatarColor(
          this.options.model.attributes.data);
      this.ui.defaultUserImage.css("background-color", userbackgroundcolor);
      if (this.isGroup) {
        this.ui.defaultGroupImage.removeClass('binf-hidden');
        this.ui.defaultUserImage.addClass('binf-hidden');
      } else {
        this.ui.defaultGroupImage.addClass('binf-hidden');
        this.ui.defaultUserImage.removeClass('binf-hidden');
      }
      this.ui.personalizedImage.addClass('binf-hidden');
    },

    getDisplayValue: function () {
      return this.getEditValue().name;
    },

    _resolvePhoto: function (photoUrl) {
      var context    = this.options.context,
          connector  = context.getObject(ConnectorFactory),
          connection = this.options.connection || connector.connection,
          cgiUrl     = new Url(connection.url).getCgiScript(),
          dPhoto     = $.Deferred(),
          imgUrl     = Url.combine(cgiUrl, photoUrl);

      var getPhotoOptions = {
        url: imgUrl,
        dataType: 'binary',
        connection: connection
      };

      connector.makeAjaxCall(getPhotoOptions).done(function (response) {
        dPhoto.resolve(response);
      }).fail(dPhoto.reject);

      return dPhoto.promise();
    },
    
    allowEditOnEnter: function() {
        var schema = this.model.get("schema");
        if (!schema.isAvailableAttribute) {
            return false;
        }
        var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
        this.dialogOpen = false;
        return canChangeToEditMode || (!this._isUserWidgetEnabled || !this.model.get('data').id);
    },

    onDestroy: function () {
      if (this.pickerView) {
        this.pickerView.destroy();
      }
      if (this.url) {
        URL.revokeObjectURL(this.url);
      }
    },

    _getChangeEventValue: function () {
      var ret = this.getValue().id;
      return ret;
    },

    onKeyPress: function (event) {
      if (event.keyCode === 13) { // enter:13
        event.preventDefault();
        event.stopPropagation();
        if (this.getStatesBehavior().isStateRead() && this.allowEditOnEnter()) {
          this.getEditableBehavior().setViewStateWriteAndEnterEditMode();
        } else if (this.getStatesBehavior().isStateWrite() && this.allowSaveOnEnter()) {
          this.getEditableBehavior().trySetValueAndLeaveEditMode(true, true);
        }
      } else if (event.keyCode === 32) {
        if (this.getStatesBehavior().isStateRead() && this.allowEditOnEnter()) {
          event.preventDefault();
          event.stopPropagation();
          this.getEditableBehavior().setViewStateWriteAndEnterEditMode();
        }
      }
      if (event.keyCode === 13 || event.keyCode === 9 || event.keyCode === 16 ||
          event.keyCode === 113) {
        if (this.alpacaField && this.alpacaField.refreshValidationState) {
          this.alpacaField.refreshValidationState(false);
        }
      } else {
        this.userPicked = false;
      }
      return true; // we handle it
    },

    onKeyDown: function (event) {
      if (event.keyCode === 27) {
        this.dropdownMenuVisible = this.options.isDropDownOpen;
        this.onUserPickerClose(event);
        event.preventDefault();
      } else if (event.keyCode === 13 || event.keyCode === 32) {
        if ($(event.target).hasClass('esoc-user-container')) {
          this.showUserProfileDialog(event);
        }
        if (this.alpacaField) {
          this.alpacaField.keyDown = true;
        }
      }
    },
    onKeyUp: function (event) {
      if (event.keyCode === 13) { // enter:13
        if (this.alpacaField && this.alpacaField.refreshValidationState &&
            !!this.alpacaField.keyDown) {
          this.alpacaField.refreshValidationState(false);
        }
        if (this.alpacaField) {
          this.alpacaField.keyDown = false;
        }
      } else if (event.keyCode === 8 || event.keyCode === 46) {
        if (event.target.value === '') {
          this.userPicked = true;
          if (this.mode === 'writeonly') {
            this.model.attributes.data = "";
          }
          if (!!this.getEditableBehavior().showActions) {
            this.getEditableBehavior().showActions(event);
          }
          this.options.isDropDownOpen = false;
        } else {
          this.userPicked = false;
        }
      } else if (event.keyCode === 27) { //escape:27
        if (this.dropdownMenuVisible) {
          event.preventDefault();
          event.stopPropagation();
        }
        this.dropdownMenuVisible = false;
      }

      this.userWidgetView = '';
    },

    handleTabKey: function (event) {
      if (!!this.options.isDropDownOpen) {
        this.pickerView.trigger('userpicker:close', event);
        event.preventDefault();
        event.stopPropagation();
      }
    },
    onMouseDown: function (event) {
      if (($(event.target.parentElement.parentElement).is('.csui-userpicker-item, .typeahead') ||
           $(event.target).hasClass('member-info')) &&
          !$(event.target).hasClass("csui-user-picker-no-results")) {
        this.userPicked = true;
      }
    }
  });

  return UserFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/usergroupfield/alpscuiusergroupfield',['module', 'csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/lib/marionette', 'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/usergroupfield/pawdusergroupfield.view', 'csui/utils/base',
  'csui/utils/contexts/factories/member',
  'csui/controls/form/pub.sub', 
  'i18n!csui/controls/form/impl/nls/lang'
], function (module, _, $, Backbone, Marionette, Alpaca, UserFieldView, base,
    MemberModelFactory, PubSub, Lang) {

  Alpaca.Fields.CsuiPAWDUserField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDUserField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'otcs_user';
    },

    postRender: function (callback) {
      this.base(callback);
      if (!!this.data && this.data !== -3) {
        var alpCtrl = this.field && this.field.parent().find('.alpaca-control');
        alpCtrl.addClass('alpaca-control-hidden');
        this.userModel = this.connector.config.context.getModel(MemberModelFactory, {
          attributes: {id: this.data || ''},
          temporary: true
        });
        var that = this;
        this.userModel.ensureFetched().done(_.bind(function () {
          that.showField(that.userModel.attributes);
          alpCtrl.removeClass('alpaca-control-hidden');
        }));
      } else {
        var data = {
          id: this.data,
          name: this.options.type_control ? this.options.type_control.name : ''
        };
        this.showField(data);
      }
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
          this.field.attr("hidden",true);
      }
    },

    showField: function (userData) {

      var data = userData;

      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length == 1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }

      this.fieldView = new UserFieldView({
        context: this.connector.config.context,
        data: data,
        applyFlag: this.options.applyFlag,
        model: new Backbone.Model({
          data: data,
          options: this.options,
          schema: this.schema,
          id: this.id
        }),
        dataId: this.name,
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        },
        id: _.uniqueId(this.id), // wrapper <div>
      });
      this.options.validator = function (callback) {
        callback({
          "status": this.fieldView && this.fieldView.userPicked,
          "message": this.fieldView && this.fieldView.userPicked ? "" : Lang.invalidUser
        });
      };
      var $field = $('<div>').addClass('alpaca-control');
      this.containerItemEl.find(".alpaca-control").replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
      PubSub.trigger(this.propertyId + 'tkl:asyncBuildRelation', this.fieldView);
    },

    getValue: function () {
      var retValue = "";
      if (!!this.data && !!this.data.id) { // updated field
        retValue = this.data.id;
      } else if (!!this.data) { // initial value
        retValue = (this.data.id === "" || this.data.id === null) ? "" : this.data;
      }
      return retValue;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      } else {
        this.fieldView.$el.trigger($.Event('field:invalid'));
      }
      return bIsValid;
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    },

    handleValidate: function () {
      var ret = this.base();
      if (!ret) {
        var arrayValidations = this.validation;
        if (this.fieldView.$el.find(".picker-container input").val() !== undefined &&
            this.fieldView.$el.find(".picker-container input").val()) {
          arrayValidations["notOptional"]["status"] = true;
          arrayValidations["notOptional"]["message"] = "";
          return ret;
        }
        for (var validation in arrayValidations) {
          if (arrayValidations[validation]["status"] === false) {
            if (validation !== "notOptional") {
              arrayValidations[validation]["status"] = true;
              arrayValidations[validation]["message"] = "";
            }
          }
        }
      }
      return ret;
    }
  });

  Alpaca.registerFieldClass("pawdusergroup", Alpaca.Fields.CsuiPAWDUserField);
  return $.alpaca.Fields.CsuiPAWDUserField;
})
;

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/usergroupfield/alpscuiuserofgroupfield',['module', 'csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/lib/marionette', 
  'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/usergroupfield/pawdusergroupfield.view', 
  'csui/utils/base',
  'csui/utils/contexts/factories/member',
  'csui/controls/form/pub.sub', 
  'i18n!csui/controls/form/impl/nls/lang'
], function (module, _, $, Backbone, Marionette, Alpaca, UserFieldView, base,
    MemberModelFactory, PubSub, Lang) {

  Alpaca.Fields.CsuiPAWDUserOfGroupField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDUserOfGroupField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'otcs_user';
    },

    postRender: function (callback) {
      this.base(callback);
      if (!!this.data && this.data !== -3) {
        var alpCtrl = this.field && this.field.parent().find('.alpaca-control');
        alpCtrl.addClass('alpaca-control-hidden');
        this.userModel = this.connector.config.context.getModel(MemberModelFactory, {
          attributes: {id: this.data || ''},
          temporary: true
        });
        var that = this;
        this.userModel.ensureFetched().done(_.bind(function () {
          that.showField(that.userModel.attributes);
          alpCtrl.removeClass('alpaca-control-hidden');
        }));
      } else {
        var data = {
          id: this.data,
          name: this.options.type_control ? this.options.type_control.name : ''
        };
        this.showField(data);
      }
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
          this.field.attr("hidden",true);
      }
    },

    showField: function (userData) {

      var data = userData;

      var id = this.id;
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length == 1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }

      this.fieldView = new UserFieldView({
        context: this.connector.config.context,
        data: data,
        applyFlag: this.options.applyFlag,
        model: new Backbone.Model({
          data: data,
          options: this.options,
          schema: this.schema,
          id: this.id
        }),
        dataId: this.name,
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        path: this.path,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        },
        id: _.uniqueId(this.id), // wrapper <div>
      });
      this.options.validator = function (callback) {
        callback({
          "status": this.fieldView && this.fieldView.userPicked,
          "message": this.fieldView && this.fieldView.userPicked ? "" : Lang.invalidUser
        });
      };
      var $field = $('<div>').addClass('alpaca-control');
      this.containerItemEl.find(".alpaca-control").replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
      PubSub.trigger(this.propertyId + 'tkl:asyncBuildRelation', this.fieldView);
    },

    getValue: function () {
      var retValue = "";
      if (!!this.data && !!this.data.id) { // updated field
        retValue = this.data.id;
      } else if (!!this.data) { // initial value
        retValue = (this.data.id === "" || this.data.id === null) ? "" : this.data;
      }
      return retValue;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      } else {
        this.fieldView.$el.trigger($.Event('field:invalid'));
      }
      return bIsValid;
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    },

    handleValidate: function () {
      var ret = this.base();
      if (!ret) {
        var arrayValidations = this.validation;
        if (this.fieldView.$el.find(".picker-container input").val() !== undefined &&
            this.fieldView.$el.find(".picker-container input").val()) {
          arrayValidations["notOptional"]["status"] = true;
          arrayValidations["notOptional"]["message"] = "";
          return ret;
        }
        for (var validation in arrayValidations) {
          if (arrayValidations[validation]["status"] === false) {
            if (validation !== "notOptional") {
              arrayValidations[validation]["status"] = true;
              arrayValidations[validation]["message"] = "";
            }
          }
        }
      }
      return ret;
    }
  });

  Alpaca.registerFieldClass("pawduserofgroup", Alpaca.Fields.CsuiPAWDUserOfGroupField);
  return $.alpaca.Fields.CsuiPAWDUserOfGroupField;
})
;


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdtxtpopup/selectfielditem',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<a role=\"menuitem\" tabindex=\"-1\" data-cstabindex=\"-1\" href=\"#\">\r\n    <span class=\"cs-label\">"
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "</span>\r\n</a>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdtxtpopup_selectfielditem', t);
return t;
});
/* END_TEMPLATE */
;

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdtxtpopup/selectfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    return " binf-dropdown-toggle\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"5":function(depth0,helpers,partials,data) {
    return "cs-icon-disabled ";
},"7":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"icon-container\">\r\n        <div class=\"csui-icon-edit inline-edit-icon edit-cancel\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.cancel || (depth0 != null ? depth0.cancel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"cancel","hash":{}}) : helper)))
    + "\"></div>\r\n      </div>\r\n";
},"9":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.applyFlag : depth0),{"name":"if","hash":{},"fn":this.program(10, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"10":function(depth0,helpers,partials,data) {
    var helper;

  return "        <div class=\"icon-container binf-hidden\">\r\n          <div class=\"csui-icon apply-all binf-hidden\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.titleApplyAll || (depth0 != null ? depth0.titleApplyAll : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"titleApplyAll","hash":{}}) : helper)))
    + "\" tabindex=\"0\"\r\n               data-cstabindex=\"0\"></div>\r\n        </div>\r\n";
},"12":function(depth0,helpers,partials,data) {
    var helper;

  return "            title=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\"\r\n";
},"14":function(depth0,helpers,partials,data) {
    var helper;

  return "            title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{}}) : helper)))
    + "\"\r\n";
},"16":function(depth0,helpers,partials,data) {
    return " disabled ";
},"18":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span>"
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "</span>\r\n";
},"20":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"placeholder\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper)))
    + "</span>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner cs-drop-down\">\r\n    <div id=\""
    + this.escapeExpression(((helper = (helper = helpers.idValueDiv || (depth0 != null ? depth0.idValueDiv : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idValueDiv","hash":{}}) : helper)))
    + "\"></div>\r\n    <button id=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtn || (depth0 != null ? depth0.idBtn : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtn","hash":{}}) : helper)))
    + "\" aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.writeModeAria || (depth0 != null ? depth0.writeModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"writeModeAria","hash":{}}) : helper)))
    + "\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\" type=\"button\"\r\n            class=\"binf-btn binf-btn-default "
    + ((stack1 = helpers.unless.call(depth0,(depth0 != null ? depth0.disabled : depth0),{"name":"unless","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n            data-binf-toggle=\"dropdown\"\r\n            aria-haspopup=\"true\"\r\n      "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + ">\r\n      <span class=\"cs-label\">"
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "</span>\r\n      <span class=\"cs-icon icon-caret-down "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.disabled : depth0),{"name":"if","hash":{},"fn":this.program(5, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\"></span>\r\n    </button>\r\n    <ul class=\"binf-dropdown-menu\" role=\"menu\" aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtn || (depth0 != null ? depth0.idBtn : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtn","hash":{}}) : helper)))
    + "\"></ul>\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isNotWriteOnly : depth0),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.program(9, data, 0)})) != null ? stack1 : "")
    + "  </div>\r\n</div>\r\n\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n      <button aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{}}) : helper)))
    + "\"\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(12, data, 0),"inverse":this.program(14, data, 0)})) != null ? stack1 : "")
    + "          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(16, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n        >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(18, data, 0),"inverse":this.program(20, data, 0)})) != null ? stack1 : "")
    + "      </button>\r\n    </div>\r\n    <div class=\"icon-container\">\r\n      <div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\"></div>\r\n    </div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdtxtpopup_selectfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/pawdtxtpopup/selectfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdtxtpopup/pawdselectfield.view',['csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone', 'csui/lib/marionette',
  'csui/controls/form/impl/fields/csformfield.editable.behavior',
  'csui/controls/form/impl/fields/csformfield.states.behavior',
  'csui/controls/form/impl/array/csformarrayfield.editable.behavior',
  'csui/controls/form/impl/array/csformarrayfield.states.behavior',
  'csui/controls/form/pub.sub', 'csui/utils/base',
  'hbs!pawdattributes/form/impl/fields/pawdtxtpopup/selectfielditem',
  'hbs!pawdattributes/form/impl/fields/pawdtxtpopup/selectfield',
  'i18n!csui/controls/form/impl/nls/lang',
  'css!pawdattributes/form/impl/fields/pawdtxtpopup/selectfield',
  'csui/lib/binf/js/binf'
], function (_, $, Backbone, Marionette, FormFieldEditable2Behavior, FormFieldStatesBehavior,
    FormArrayFieldEditable2Behavior, FormArrayFieldStatesBehavior, PubSub, base, itemTemplate,
    collectionTemplate, lang) {
  "use strict";

  var SelectFieldPAWDItemView = Marionette.ItemView.extend({

    tagName: 'li',

    template: itemTemplate,

    events: {
      'click >a': 'onClicked',
      'keydown >a': 'onKeyInView',
      'keyup >a': 'onKeyUp',
      'mouseenter >a': 'showTitle',
      'mouseover >a': 'showTitle'
    },

    constructor: function SelectFieldPAWDItemView(options) {
      Marionette.ItemView.prototype.constructor.apply(this, arguments);
      this.listenTo(this.model, 'change', this.render);
      this.dropdownMenuVisible = false;
    },

    showTitle: function (event) {
      event.preventDefault();
      event.stopPropagation();
      var anchorEleWidth = this.$(event.target).closest("a").width(),
          spanEle        = this.$(event.target).width();
      if (spanEle > anchorEleWidth) {
        this.$(event.target).attr("title", this.model.get("name"));
      }
    },

    activate: function (event) {
      var eventKeyCode = event.charCode || event.which;
      this.triggerMethod('click:link', eventKeyCode);
    },

    onClicked: function (event) {
      event.preventDefault();
      event.stopPropagation();
      this.activate(event);
    },

    onKeyInView: function (event) {
      var eventKeyCode = event.charCode || event.which;
      if (eventKeyCode === 13) { // enter(13)
        event.preventDefault();
        event.stopPropagation();
        this.onClicked(event);
      } else if (eventKeyCode === 27) { // escape(27)
        event.preventDefault();
        event.stopPropagation();
      } else if (eventKeyCode === 32 || eventKeyCode === 9) { // space(32), tab(9)
        event.preventDefault();
        event.stopPropagation();
        setTimeout(_.bind(function () {  // need this for the desired effect
          this.onClicked(event);
        }, this), 200);
      } else {
        this.triggerMethod("dropdown:scroll", event);
      }
    },

    onKeyUp: function (event) {
      var eventKeyCode = event.charCode || event.which;
      if (eventKeyCode === 27) { // escape(27)
        this._parent.escapePressed = true;
        event.preventDefault();
        event.stopPropagation();
        this.triggerMethod('keypress:escape');
      }
    }
  });

  var SelectPAWDFieldView = Marionette.CompositeView.extend({

    constructor: function SelectPAWDFieldView(options) {

      if (!!options.model.attributes.options.isMultiFieldItem) {
        this.behaviors = _.extend({
          FormFieldEditable: {
            behaviorClass: FormArrayFieldEditable2Behavior
          },
          FormFieldStates: {
            behaviorClass: FormArrayFieldStatesBehavior
          }
        }, this.behaviors);
      } else {
        this.behaviors = _.extend({
          FormFieldEditable: {
            behaviorClass: FormFieldEditable2Behavior
          },
          FormFieldStates: {
            behaviorClass: FormFieldStatesBehavior
          }
        }, this.behaviors);
      }

      Marionette.CompositeView.prototype.constructor.apply(this, arguments);
      this.model = new Backbone.Model();

      if (this.options.selected) {
        this._setSelection(this.options.selected);
      } else {
        this.resetSelection();
      }
      this.listenTo(this.collection, 'change', this._refreshSelection);
      this.listenTo(this.model, 'change', this._updateSelection);
      this.listenTo(this.model, 'change', this.render);
      this.listenTo(this, "dropdown:scroll", this._dropdownScroll);

      if (!this.options.dataId) {
        this.options.dataId = this.options.id;
      }

      this.mode = this.options.mode;
      this.mode = (this.options.alpaca && this.options.alpaca.schema.readonly) ? 'readonly' :
                  'read';
      this.$el.addClass(this.mode === 'readonly' ? 'cs-formfield-readonly' : '');

      this.curVal = this.model.clone();

      this.oldVal = this.model.clone();

      this.alpacaField = this.options.alpacaField;

      if (this.options.alpaca) {
        if (options.alpaca.options.setRequiredFieldsEditable && this.mode !== "readonly") {
          this.mode = 'writeonly';
        }
      }
      this.model.set('schema', {readonly: (this.mode === 'readonly')}, {silent: true});
      this.deferLoad = Array.isArray(this.options.alpaca.schema.enumExtended);
    },

    onChildviewDropdownScroll: function (childView, event) {
      this._dropdownScroll(event);
    },

    _dropdownScroll: function (event) {
      var desiredElement   = [],
          typedChar        = '',
          shiftKeyPressed  = false,
          matchItemsValues = [],
          matchItemsIndex  = [];
      if (event.constructor.name == "SelectFieldPAWDItemView") {
        event = arguments[1];
      }
      typedChar = event.key;
      shiftKeyPressed = event.shiftKey;
      this.$el.find("li").each(function (idx, item) {
        var itemVal = '';
        if (shiftKeyPressed) {
          itemVal = item.textContent.trim().charAt(0).toUpperCase();
        } else {
          itemVal = item.textContent.trim().charAt(0).toLowerCase();
        }
        if (itemVal == typedChar) {
          matchItemsValues.push(item.textContent.trim());
          matchItemsIndex.push(idx);
        }
      });
      var previousActivElement = this.$el.find("li.binf-active").text().trim();
      this.$el.find("li.binf-active").removeClass();
      var position = $.inArray(previousActivElement, matchItemsValues);
      if (position != -1) {
        desiredElement = this.$el.find("li").eq(matchItemsIndex[position + 1]);
      } else {
        desiredElement = this.$el.find("li").eq(matchItemsIndex[0]);
      }
      if (desiredElement.length > 0) {
        this.ui.dropdown.scrollTop(0);
        this.ui.dropdown.scrollTop(desiredElement.position().top);
        desiredElement.find("a").trigger("focus");
        desiredElement.addClass("binf-active");
        !this.deferLoad && this.ui.dropdown.perfectScrollbar("update");
      }
    },
    className: 'cs-formfield cs-selectfield binf-dropdown',

    template: collectionTemplate,

    templateHelpers: function () {
      var options, data,
          label           = lang.selectValueLabel,
          fieldName,
          multiFieldLabel = "",
          value           = lang.noValue,
          readModeAria    = "",
          writeModeAria   = "",
          isReadOnly      = this.mode === "readonly",
          isRequired      = false,
          requiredTxt     = "",
          schema = this.options.model.get('schema');
      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.alpacaField) {
        fieldName = this.options.model.get('options') ?
                    this.options.model.get('options').label :
                    (this.alpacaField.parent && this.alpacaField.parent.options) ?
                    this.alpacaField.parent.options.label : "";
      }

      if (!!this.options.model.get('data')) {
        value = this.options.model.get('data');
      }
      if (this.options.model) {
        options = this.options.model.get('options');
        data = this.options.model.get('data');
      }

      if (options && options.placeholder) {
        label = options.placeholder;
      }  else if (schema && schema.disabled) {
        label = lang.noValueSet;
      }

      if (this.alpacaField && this.alpacaField.options &&
        this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
          this.alpacaField.parent.options.label : "";
      }

      if (multiFieldLabel) {
        fieldName = multiFieldLabel;
      }

      var hasData      = data !== "" && data !== null && this.options.hasValue,
          selectedText = hasData ? this.model.get('name') : lang.noValue;

      if(this.deferLoad && !hasData && this.model.get('id')) {
        selectedText = this.model.get('name');
        hasData = true;
      }
      
      readModeAria = isReadOnly ? _.str.sformat(lang.fieldReadOnlyAria, fieldName, selectedText)
          : _.str.sformat(lang.fieldEditAria, fieldName, selectedText) + requiredTxt;

      writeModeAria = _.str.sformat(lang.fieldReadOnlyAria, fieldName, selectedText) + requiredTxt;

      var idBtn = this.options.alpacaField ? this.options.alpacaField.id : _.uniqueId("empty"),
          disabled =  this.alpacaField ? !!this.alpacaField.schema.disabled : this.options.alpaca.schema.disabled;
      return {
        hasData: hasData,
        isNotWriteOnly: this.mode !== 'writeonly',
        mode: this.mode,
        emptyLabel: disabled || isReadOnly ? lang.noValueSet : label,
        idBtn: idBtn,
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        idValueDiv: idBtn + "ValueDiv",
        applyFlag: options.applyFlag,
        isReadOnly: isReadOnly,
        noValue: lang.noValue,
        readModeAria: readModeAria,
        writeModeAria: writeModeAria,
        isRequired: isRequired,
        disabled:disabled,
        titleApplyAll: lang.titleApplyAll
      };

    },

    childView: SelectFieldPAWDItemView,
    childViewContainer: 'ul',

    ui: {
      toggle: '.binf-dropdown-toggle',
      dropdown: '.binf-dropdown-menu',
      selectedLabel: '.binf-dropdown-toggle >.cs-label',
      caret: '.icon-caret-down',

      writeField: '.cs-field-write button',
      readField: '.cs-field-read button'
    },

    events: {
      'keydown @ui.writeField': 'onKeyInView',
      'keyup @ui.writeField': 'onKeyUp',
      'shown.binf.dropdown': 'onShowDropDown',
      'show.binf.dropdown': 'onBeforeShowDropDown',
      'hidden.binf.dropdown': 'onHideDropDown'
    },

    setMode: function (mode) {
      this.mode = mode;
      this.getStatesBehavior().state = undefined;
      return;
    },

    selectField: true,

    onRender: function () {
      this.ui.selectedLabel.text(this.model.get('title'));
      this.ui.toggle.off('click');
      setTimeout(_.bind(function () {
        var event = $.Event('tab:content:field:changed');
        this.$el.trigger(event);
      }, this), 100);
      this.alpacaField && this.alpacaField.setValue(this.model.id);
    },

    onBeforeShowDropDown: function () {
      if (base.isMSBrowser() || (base.isTouchBrowser() && base.i18n && base.i18n.settings.rtl)) {
        var inputEle = this.$el.find(".cs-drop-down");
        base.adjustDropDownField(inputEle, this.ui.dropdown, true, this, this.hideDropdown,
            this.ui.dropdown);
      }
    },

    handleToggle: function() {
      if (this.alpacaField && this.alpacaField.options && !this.alpacaField.options.isMultiFieldItem) {
        if(!this.isDropdownOpen()){
          this._handleToggleEvent = true;
          this.$el.find(".binf-dropdown-toggle").trigger("click");          
        }
      }
    },

    _createSelectOption: function (text) {
      var listElm = document.createElement("li");
      var anchorElm = document.createElement("a");
      anchorElm.setAttribute('href',"#");
      anchorElm.setAttribute('role',"menuitem");
      anchorElm.setAttribute('tabindex',"-1");
      anchorElm.setAttribute('data-cstabindex',"-1");
      var spanElm = document.createElement("span");
      spanElm.className = "cs-label";
      spanElm.innerText = text;
      listElm.appendChild(anchorElm);
      anchorElm.appendChild(spanElm);
      var self = this;
      anchorElm.addEventListener("click", function (event) {
        event.stopPropagation();
        event.preventDefault();
        var data = event.target.textContent;
        self.hideDropdown(self);
        self.model.set({ id: data, name: data });
      });
      return listElm;
    },

    onShowDropDown: function () {
      if (this.deferLoad) {
        var options = this.ui.dropdown[0].querySelectorAll('li');
        var isDeferLoadDone = options.length >= this.options.alpaca.schema.enumExtended.length + this.options.alpaca.schema.enum.length;
        if (!isDeferLoadDone) {
          for (var i = 0; i < this.options.alpaca.schema.enumExtended.length; i++) {
            var enumValue = this.options.alpaca.schema.enumExtended[i];
            var option = this._createSelectOption(enumValue);
            this.ui.dropdown[0].appendChild(option);
          }
        }
      }
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode'),
      customSearchForm = this.$el.closest('.csui-custom-search-formitems');
      if (!!scrollableCols && !scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.addClass('csui-dropdown-open');
      }
      if (base.isTouchBrowser() && !!customSearchForm && !customSearchForm.hasClass('csui-dropdown-open')) {
        customSearchForm.addClass('csui-dropdown-open').css("overflow", "hidden");
      }
      this.ui.dropdown.removeClass('dropup-menu');
      if(this.deferLoad) {
        this.ui.dropdown.css({"overflow-y": "auto", "max-height": "auto"});
      } else {
        this.ui.dropdown.css({"overflow": "hidden", "max-height": "auto"});
        this.ui.dropdown.perfectScrollbar({suppressScrollX: true});
      }
      if (!base.isMSBrowser() || !(base.isTouchBrowser() && base.i18n && base.i18n.settings.rtl)) {
        var inputEle = this.$el.find(".cs-drop-down");
        base.adjustDropDownField(inputEle, this.ui.dropdown, true, this, this.hideDropdown,
            this.ui.dropdown);
      }
      this.options.isDropDownOpen = true;
      
      if(!!this._handleToggleEvent) {
        var editableBehavior = this.getEditableBehavior();
        this.ui.dropdown.on('focusout', _.bind(editableBehavior.onFocusOutWrite, editableBehavior));
      }
      if (!!this.getEditableBehavior().hideActions) {
        this.getEditableBehavior().hideActions();
      }
      var self = this;
      setTimeout(function () {
        if(self.deferLoad) {
          self.ui.dropdown.scrollTop(1);
        } else {
          self.ui.dropdown.perfectScrollbar("update");
        }
      }, 1);
    },

    onHideDropDown: function () {
      this.ui.dropdown.off('focusout');
      this.options.isDropDownOpen = false;
      var scrollableCols = this.$el.closest('.csui-scrollable-writemode'),
      customSearchForm = this.$el.closest('.csui-custom-search-formitems');
      if (!!scrollableCols && scrollableCols.hasClass('csui-dropdown-open')) {
        scrollableCols.removeClass('csui-dropdown-open');
      }
      if (!!customSearchForm && customSearchForm.hasClass('csui-dropdown-open')) {
        customSearchForm.removeClass('csui-dropdown-open');
      }
      if (this.getStatesBehavior().isStateWrite() && this.getStatesBehavior().hasWriteFocus() &&
          !!this.getEditableBehavior().showActions) {
        this.getEditableBehavior().showActions();
      }
      if ((this.$el.parents(".csui-multivalue-container").length === 0) &&
          (this.$el.find(".binf-dropdown-toggle")[0] != document.activeElement) &&
          !this.escapePressed) {
        this.getEditableBehavior().trySetValueAndLeaveEditMode(true, true);
      }
      this.escapePressed = false;
    },

    onKeyUp: function (event) {
      var eventKeyCode = event.charCode || event.which;
      if (event.keyCode == 27 && this.options.mode === "create") {
        if (this.dropdownMenuVisible) {
          event.preventDefault();
          event.stopPropagation();
        }
        var applyAllIcon = this.$el.find(".icon-container");
        applyAllIcon[0].classList.add("binf-hidden");
        applyAllIcon.attr("data-cstabindex", -1);
        applyAllIcon.attr("tabindex", -1);
      }
      this.dropdownMenuVisible = false;
    },

    onKeyInView: function (event) {
      var eventKeyCode = event.charCode || event.which;

      if (eventKeyCode === 27 || eventKeyCode === 9) { // escape(27)
        if (this.isDropdownOpen()) {
          this.dropdownMenuVisible = this.isDropdownOpen();
          event.preventDefault();
          event.stopPropagation();
          this.hideDropdown(this);
        }
      } else {
        this.trigger("dropdown:scroll", event);
      }
    },

    onChildviewKeypressEscape: function (childView) {
      if (this.isDropdownOpen()) {
        this.hideDropdown(this);
        this.ui.toggle.trigger('focus');
      }

    },

    onChildviewClickLink: function (childView, eventKeyCode) {
      if (this.getValue().id === childView.model.get('id')) {
        this.options.isDropDownOpen = false;
        this.hideDropdown(this);
        this.ui.toggle.trigger('focus');
      } else {
        this._setSelection(childView.model);
        this.ui.writeField.trigger('focus');
        this.alpacaField && this.alpacaField.setValue(this.model.id);
        this.ui.writeField.trigger("change");
        if (this.getValue().id === this.curVal.id && this.getEditableBehavior() &&
            !!this.getEditableBehavior().hideActions) {
          var event = event || arguments[0];
          this.getEditableBehavior().hideActions(event);
        }
        if (this.isDropdownOpen()) {
          this.options.isDropDownOpen = true;
        } else {
          this.options.isDropDownOpen = false;
          var scrollableCols = this.$el.closest('.csui-scrollable-writemode'),
            customSearchForm = this.$el.closest('.csui-custom-search-formitems');
          if (!!customSearchForm && customSearchForm.hasClass('csui-dropdown-open')) {
            customSearchForm.removeClass('csui-dropdown-open');
          }
          if (!!scrollableCols && scrollableCols.hasClass('csui-dropdown-open')) {
            scrollableCols.removeClass('csui-dropdown-open');
          }
          this.$el.parents(".csui-normal-scrolling").css("overflow", "auto");

        }
      }
      this.options.alpacaField && this.options.alpacaField.refreshValidationState(false);
    },

    getDisplayValue: function () {
      return this.getValue().get('name');
    },

    onChildviewClearActiveTab: function (childView) {
      this.children.each(function (view) {
        if (view.$el.hasClass("binf-active")) {
          view.$el.removeClass("binf-active");
        }
      });
    },

    resetSelection: function () {
      this.model.set({
        id: null,
        name: '<' + lang.selectFieldDefaultLabel + '>', //lang.labelNoSelection,
        icon: ''
      });
    },

    _setSelection: function (model) {
      var value = model.pick('id', 'name');
      this.options.model.attributes.data = value.id;
      this.model.set(value);

      return;
    },

    _updateSelection: function () {
      this.ui.selectedLabel.text(this.model.get('name'));
      this.trigger('selection:changed');
      this.options.hasValue = true;
    },

    _refreshSelection: function (model) {
      if (model.get('id') === this.model.get('id')) {
        this._setSelection(model);
      }
    },

    serializeData: function () {
      return _.defaults({
        id: _.uniqueId()
      }, this.model.toJSON());
    },

    _raiseValueChanged: function () {

      var data = {
        fieldvalue: this.getValue().id,
        fieldid: this.options.dataId,
        fieldpath: this.options.path,
        targetfieldpath: this.options.path,
        fieldView: this
      };
      this.trigger('field:changed', data);
      PubSub.trigger(this.options.dataId + 'dependentattrchanged', this);
      var event = $.Event('field:changed');
      _.extend(event, data);
      this.$el.trigger(event);
    },

    isReadyToSave: function () {
      return $(document.activeElement).hasClass("csui-icon apply-all") ? false :
             $.contains($(this.$el)[0], document.activeElement);
    },

    isDropdownOpen: function () {
      return !this.ui.dropdown.is(":hidden");
    },

    hideDropdown: function (view) {
      view = view.originalEvent instanceof Event ? this : view;
      if (view.isDropdownOpen()) {
        view.ui.writeField.trigger('focus');
        view.ui.toggle.binf_dropdown('toggle');
        if (!!view.getEditableBehavior().showActions) {
          view.options.isDropDownOpen = false;
          var scrollableCols = view.$el.closest('.csui-scrollable-writemode'),
          customSearchForm = view.$el.closest('.csui-custom-search-formitems');
          if (!!customSearchForm && customSearchForm.hasClass('csui-dropdown-open')) {
            customSearchForm.removeClass('csui-dropdown-open');
          }
          if (!!scrollableCols && scrollableCols.hasClass('csui-dropdown-open')) {
            scrollableCols.removeClass('csui-dropdown-open');
          }
          view.getEditableBehavior().showActions();
        }
      }

    },

    getEditValue: function () {
      return this.getValue();
    },

    getOldValue: function () {
      return this.oldVal;
    },

    getValue: function () {
      var val = this.model;
      return val;
    },

    setValue: function (value, silent) {
      this.oldVal = this.curVal;
      this.curVal = value;
      this._setSelection(value);
      !silent && this._raiseValueChanged();
    },

    allowEditOnClickReadArea: function () {
      return true;
    },

    allowEditOnEnter: function () {
      return true;
    },

    allowSaveOnEnter: function () {
      return true;
    },

    setStateRead: function (validate) {
      if (this.curVal.id !== this.getValue().id) {
        this._setSelection(this.curVal);
        this.alpacaField && this.alpacaField.setValue(this.curVal.id);
        if (this.alpacaField && this.alpacaField.validate()) {
          this.alpacaField.refreshValidationState(false);
        }
      }
      return false;
    },

    setStateWrite: function () {
      return false;
    },

    trySetValue: function (validate) {
      this._setSelection(this.getValue());
      var isEditedValue = (this.getValue().id !== this.curVal.id),
          bValid        = isEditedValue;
      validate = validate ? validate : bValid;
      if (this.alpacaField) {
        bValid = this.alpacaField.setValueAndValidate(this.model.id, validate);
      }
      if (isEditedValue) {
        if (bValid) {
          this.curVal = this.getValue().clone();
          this._raiseValueChanged();
        } else if (this.alpacaField.schema.required && !bValid) {
          this.$el.trigger($.Event('field:invalid'));
        } else if (!this.alpacaField.schema.required) {
          this.curVal = this.getValue().clone();
          this._raiseValueChanged();
        }
      } else {
        if (this.alpacaField && this.alpacaField.schema && this.alpacaField.schema.required &&
            !isEditedValue) {
          this.$el.trigger($.Event('field:invalid'));
        }
        setTimeout(_.bind(function () {
          var event = $.Event('tab:content:field:changed');
          this.$el.trigger(event);
        }, this), 100);
      }
      return bValid;
    },

    setFocus: function () {
      return;
    },

    getEditableBehavior: function () {
      return this._behaviors[0];
    },

    getStatesBehavior: function () {
      return this._behaviors[1];
    },

    resetOldValueAfterCancel: function () {
      return false;
    }

  });

  return SelectPAWDFieldView;

});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdtxtpopup/alpcsuipawdselectfield',[
  'csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/lib/marionette', 'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/pawdtxtpopup/pawdselectfield.view',
  'csui/utils/types/date', 'i18n!csui/controls/form/impl/nls/lang',
  'csui/lib/underscore.string'
], function (_, $, Backbone, Marionette, Alpaca, SelectFieldView, date,
    lang) {
  'use strict';

  Alpaca.Fields.CsuiPAWDTexPopUpSelectField = Alpaca.Fields.SelectField.extend({
    constructor: function CsuiPAWDTexPopUpSelectField(container, data, options, schema, view,
        connector,
        onError) {
      this.excludeNoneOption = options.removeDefaultNone !== undefined &&
                               options.removeDefaultNone;
      this.base(container, data, options, schema, view, connector, onError);
      if (Array.isArray(this.schema.enum) && this.schema.enum.length > MAX_COUNT) {
        this.schema.enumExtended = this.schema.enum.slice(MAX_COUNT);
        this.schema.enum = this.schema.enum.slice(0, MAX_COUNT);
      }
      if (!this.schema.isAvailableAttribute) {
		  
        this.schema.readonly = true;
      }
    },

    getFieldType: function () {
      return 'select';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      this.field.parent().find('label').on('click', _.bind(this.onClickLabel, this));
      if( !this.schema.isVisibleAttribute ){
          this.field.attr("hidden",true);
      }
    },

    onClickLabel: function(e){
      e.stopPropagation();
      e.preventDefault();
      this.fieldView && this.fieldView.ui && this.fieldView.ui.readField.trigger(e.type);
    },

    showField: function () {
      var collectionData = [];

      var bNullValueFound = false;
      if (this.options.optionLabels) {
        collectionData = _.zip(this.schema['enum'], this.options.optionLabels).map(
            function (cur) {
              bNullValueFound = bNullValueFound || (cur[0] === null || cur[0] === '');
              return {id: cur[0], name: cur[1]};
            });
        ensureDateFormat(collectionData);
      } else if (Array.isArray(this.schema.items.enum)) {
        for (var i = 0; i < this.schema.items.enum.length; i++) {
          var cur = this.schema.items.enum[i];
          bNullValueFound = bNullValueFound || (cur[0] === null || cur[0] === '');
          collectionData.push({ id: cur, name: cur });
        }
      } else if (this.options.dataSource) {
        collectionData = $.map(this.options.dataSource, function (value, index) {
          return {id: index, name: value};
        });
      }

      if (!bNullValueFound && !this.excludeNoneOption) {
        collectionData.splice(0, 0, {
          id: null,
          name: '<' + lang.selectFieldDefaultLabel + '>'
        });
      }

      var collection = new Backbone.Collection(collectionData),
          selection = {},
          hasValue = true,
          isDataNotNaN = this.schema.type === "number" ? !isNaN(this.data) : true;
      if (this.data !== null && this.data !== "" && isDataNotNaN) {
        var name = !this.schema.enumExtended ? collection.get(this.data) && collection.get(this.data).get('name') : this.data;
        selection = new Backbone.Model({
          id: this.data,
          name: name
        });
      } else if (this.excludeNoneOption) {
        selection = new Backbone.Model({
          id: this.options.mode === 'create' ? collection.models[0].attributes.id : null,
          name: collection.models[0].attributes.name
        });
        hasValue = this.options.mode === 'create';
      } else {
        selection = new Backbone.Model({
          id: null,
          name: '<' + lang.selectFieldDefaultLabel + '>'
        });
      }
      var id4Label,
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement   = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      var id = this.id;
      this.fieldView = new SelectFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          id: id
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label, // this will remain undefined if the label does not exist
        descriptionId: id4Description,
        selected: selection,
        collection: collection,
        mode: this.options.mode,
        path: this.path,
        dataId: this.name,
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        },
        hasValue: hasValue
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
    },

    setValueAndValidate: function (value, validate) {
      if (this.fieldView.mode !== "writeonly") {
        if (value instanceof Object) {
          if (value.id === null) {
            this.setValue(value.id);
          } else {
            this.setValue(value);
          }
        } else {
          this.setValue(value);
        }
      } else {
        this.setValue(value);
      }

      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
      }
      this.refreshValidationState(false);
      return bIsValid;
    },

    _validator: function (callback) {
      var value = this.getValue();

      if (this.schema.required && value === "") {
        callback({
          "status": false,
          "message": "This field is required"
        });
      } else {
        callback({
          "status": true
        });
      }
    },

    validate: function () {
      var ret = this.base();
      this.validation = _.omit(this.validation, "invalidValueOfEnum");
      return ret;
    },

    setValue: function (value) {
      value === null ? this.base("") : this.base(value);
    },

    getValue: function () {
      return this.base();
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });
  function ensureDateFormat(collectionData) {
    _.each(collectionData, function (item) {
      var value = item.id,
          formatted;
      if (typeof value === 'string') {
        formatted = tryFormatServerIso(value);
        if (formatted) {
          item.name = formatted;
        } else {
          formatted = tryFormatServerDotNet(value);
          if (formatted) {
            item.name = formatted;
          }
        }
      }
    });
  }
  function tryFormatServerIso(value) {
    if (/^\d\d\d\d-\d\d-\d\dT\d\d:\d\d:\d\dZ?$/.test(value)) {
      return date.formatExactDate(value);
    }
  }
  function tryFormatServerDotNet(value) {
    if (/^D\/\d\d\d\d\/\d+\/\d+:\d+:\d+:\d+$/.test(value)) {
      var parts = /^D\/(\d\d\d\d)\/(\d+)\/(\d+):(\d+):(\d+):(\d+)$/.exec(value),
          label = _.str.sformat('{0}-{1}-{2}T{3}:{4}:{5}', parts[1],
            padWithTwoDigits(parts[2]), padWithTwoDigits(parts[3]),
            padWithTwoDigits(parts[4]), padWithTwoDigits(parts[5]),
            padWithTwoDigits(parts[6]));
      return date.formatExactDate(label);
    }

    function padWithTwoDigits(number) {
      return _.str.lpad(number, 2, '0');
    }
  }

  Alpaca.registerFieldClass('pawdstringpopup', Alpaca.Fields.CsuiPAWDTexPopUpSelectField, 'bootstrap-csui');

  return Alpaca.Fields.CsuiPAWDTexPopUpSelectField;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawddocnumberfield/csformfield.editable.behavior',['csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/handlebars',
  'csui/lib/marionette', 'csui/controls/form/pub.sub', "csui/utils/log",
  'i18n!csui/controls/form/impl/nls/lang',
  'csui/utils/base'
], function (_, $, Handlebars, Marionette, PubSub, log, lang, base) {

  var FormFieldEditable2Behavior = Marionette.Behavior.extend({

    constructor: function FormFieldEditable2Behavior(options, view) {
      Marionette.Behavior.prototype.constructor.apply(this, arguments);
      this.view = view;
      this.isIE11 = base.isIE11();
      this.view.childTKLViews = [];
      this.view.parentViews = [];
      this.view.cancelClicked = false;
      if (!this.view.isTKLField) {
        this.view.isNonTKLField = true;
      }
      this.tabableElements = [];
      this.tabContentSelectors = 'input:visible, .cs-field-write button:visible:not(:disabled),' +
                                 'textarea:visible, .icon-date_picker:visible';
      if (options.tabContentSelectors) {
        if (options.overrideTabContentSelectors) {
          this.tabContentSelectors = options.tabContentSelectors;
        } else {
          this.tabContentSelectors += ', ' + options.tabContentSelectors;
        }
      }

      this.view.formView = this.view.options.alpacaField && 
                            this.view.options.alpacaField.connector.config.formView;
      this.view.isCustomView = !!(this.view.formView && this.view.formView.options.customView);

      if (!this.view.isBooleanField && !!this.view.options.alpacaField) {
        var idToListen, isSetType;
        if (this.view.isCustomView) {
          idToListen = this.view.options.alpacaField.schema.fieldID;
        } else {
          isSetType = this.view.options.alpacaField.parent && 
            this.view.options.alpacaField.parent.parent;
          if (isSetType) {
            isSetType = isSetType.parent && isSetType.parent.options.isSetType;
          }
          idToListen = this.view.options.alpacaField.propertyId || 
            (this.view.options.alpacaField.parent &&
              this.view.options.alpacaField.parent.propertyId);          
        }
        if (idToListen) {
          if (isSetType) {
            if (this.isMultiFieldView()) {
              idToListen += '_' + this.view.options.alpacaField.parent.parent.name.split('_').pop();
            } else {
              idToListen += '_' + this.view.options.alpacaField.parent.name.split('_').pop();
            }
          }
          PubSub.off(idToListen + 'tkl:buildRelation');  //remove duplicate
          this.listenTo(PubSub, idToListen + 'tkl:buildRelation',
              this.buildRelation);
        }

        this.listenTo(this.view, 'selection:changed', function () {
          this.view.trigger('parenttkl:changed', this.view.childTKLViews);
        });
        this.listenTo(this.view, 'parenttkl:changed', this.changeChildrenValues);
      }

      this.view.getEditableBehavior = _.bind(function () {
        return this;
      }, this);
      this.listenTo(this.view, 'field:changed', function () {
        this.view.isValidField = false;
      });

      this.view.listenTo(this.view, 'render disable:field',_.bind(function () {
        this.disableField();
      }, this));
      this.view.listenTo(this.view.formView, 'request:completed', _.bind(function(){
        if (this.view.formView && this.view.formView.propagatedView 
          && this.isEventPending) {
          this.view = this.view.formView.propagatedView;
          this.setViewStateWriteAndEnterEditMode();
        }
      },this));
    },

    ui: function () {

      return _.extend({
        editIcon: '.csui-icon-edit.icon-edit',
        cancelIcon: '.edit-cancel',
        icons: '.inline-edit-icon',
        readArea: '.cs-field-read',
        readAreaInner: '.cs-field-read-inner',
        writeArea: '.cs-field-write',
        applyAll: '.apply-all'

      }, this.view.ui);
    },

    events: {
      'click @ui.editIcon': 'onEditIconClicked',
      'mouseleave @ui.editIcon': 'onMouseOutRead',
      'mousedown @ui.applyAll': 'onApplyAllClicked',
      'keydown @ui.applyAll': 'onApplyAllClicked',
      'click @ui.cancelIcon': 'onCancelClicked',
      'mousedown @ui.cancelIcon': 'onMouseDownCancel',
      'touchend @ui.cancelIcon': 'onMouseDownCancel',

      'mouseup @ui.readField': 'onMouseupRead',

      'click @ui.readArea': 'onReadAreaClicked',
      'mouseleave @ui.readArea': 'onMouseOutRead',
      'mouseover @ui.readArea': 'onMouseOverRead',

      'focusout @ui.writeField': 'onFocusOutWrite',
      'focusout @ui.writeArea': 'onFocusOutWriteArea',
      'focusin @ui.writeField': 'onFocusInWrite',
      'focusin @ui.subInputField': 'actionOnFocusIn',

      'focusout @ui.readField': 'onFocusOutRead',
      'focusin @ui.readField': 'onFocusInRead',

      "keypress @ui.writeField": "onChangeWriteField",
      "input @ui.writeField": "onChangeWriteField",
      "change @ui.writeField": "onChangeWriteField",

      //'paste': 'onKeyPress',
      //'keypress': 'onKeyPress',
      'keydown': 'onKeyDown',
      'mousedown': 'onMouseDown',
      'touchend': 'onMouseDown'
    },

    onRender: function () {
      this.hasReadFocus() ? this._showEditIcon() : this._hideEditIcon();
      (this.view.mode === 'writeonly') && this._hideCancelIcon();
      this.mouseDownCancel = false;
    },

    disableField: function () {
      if (this.view.ui.writeField && this.view && this.view.alpacaField &&
          this.view.alpacaField.schema && this.view.alpacaField.schema.disabled) {
        this.view.ui.writeField.removeAttr('disabled');
        this.view.ui.writeField.attr('readonly', true);
        this.view.ui.writeField.attr('aria-disabled', true);
        this.view.ui.writeField.addClass('csui-formfield-disabled');
      }
    },

    onDestroy: function () {
      this.unsetCheckShowEditIcon();
    },

    buildRelation: function (childView) {
      if (this.isMultiFieldView(childView)) {
        if (this.view.childTKLViews.indexOf(childView.alpacaField.parent) === -1) {
          this.view.childTKLViews.push(childView.alpacaField.parent);
        }
        childView.alpacaField.parent.parentRelations = childView.alpacaField.parent.parentRelations ?
                                                       childView.alpacaField.parent.parentRelations :
            [];
        if (childView.alpacaField.parent.parentRelations.indexOf(this.view) === -1) {
          childView.alpacaField.parent.parentRelations.push(this.view);
        }
      } else {
        if (this.view.childTKLViews.push(childView) === -1) {
          this.view.childTKLViews.push(childView);
        }
      }
      childView.parentViews = childView.parentViews ? childView.parentViews : [];
      if (childView.parentViews.indexOf(this.view) === -1) {
        childView.parentViews.push(this.view);
      }
    },

    isMultiFieldView: function (view) {
      view || (view = this.view);
      var alpacaField = view.alpacaField || view.options.alpacaField;
      return (!view.isTKLField && !view.isNonTKLField) ||
             (alpacaField.options.isMultiFieldItem && !!alpacaField.parent &&
              !!alpacaField.parent.schema.maxItems &&
              alpacaField.parent.schema.maxItems > 1);
    },

    isDropDownOpen: function () {
      if (this.view.alpacaField !== undefined) {
        return (this.view.alpacaField.type !== "select" && this.view.options.isDropDownOpen) ||
               (this.view.alpacaField.type === "select" &&
                (!!this.view.isDropdownOpen && this.view.isDropdownOpen()));
      } else {return false;}
    },

    onMouseDown: function () {
      this.escapePressed = false;
      this.mouseDownCancel = false;
      this.view.cancelClicked = false;
      if (this.view.alpacaField) {
        this.view.alpacaField.parent.cancelClicked = false;
      }
      if (this.isIE11) {
        if (!!this.ui.writeField && !this.ui.writeField.val()) {
          this.tabPressed = undefined;
        } else {
          this.tabPressed = false;
        }
      }
    },

    cancelViewInEditMode: function (childEditableBehavior) {
      childEditableBehavior._resetOldValue();
      var childAlpacaField       = childEditableBehavior.view.alpacaField,
          skipRequiredValidation = childAlpacaField && childAlpacaField.schema.required &&
                                   !childAlpacaField.options.validate ? true :
                                   false,
          dateTimePicker         = this.view.$el.find('.binf-datetimepicker-widget');
      if (base.isLandscape() && dateTimePicker.length > 0) {
        dateTimePicker.hide();
      }
      if (skipRequiredValidation) {
        childAlpacaField.schema.required = false;
        childAlpacaField.options.validate = true;
      }
      if (childAlpacaField) {
      childAlpacaField.setValueAndValidate(childEditableBehavior.view.oldVal,
          true);
      }
      if (skipRequiredValidation) {
        childAlpacaField.schema.required = true;
        childAlpacaField.options.validate = false;
      }
      if (!this.escapePressed) {
        childEditableBehavior.setViewReadOnlyAndLeaveEditMode(true, true);
      }
      this.escapePressed = false;
      childEditableBehavior.$el.removeClass('cs-formfield-invalid');
    },

    onCancelClicked: function () {
      var that = this;
      if (!!PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.length > 0) {
        var targetView;
        for (var i = PubSub.tklHelpers.viewsInWriteMode.length - 1; i >= 0 && !!PubSub.tklHelpers;
             i--) {
          targetView = PubSub.tklHelpers.viewsInWriteMode[i];
          if (!!targetView) {
            targetView.alpacaField.parent.cancelClicked = true;
            that.isMultiFieldView(targetView) ?
            targetView.alpacaField.parent.getFieldEl().find('.csui-bulk-edit-cancel').click() :
            targetView.getEditableBehavior().cancelViewInEditMode(targetView.getEditableBehavior());
            targetView.cancelClicked = false;
          }
        }
      } else {
        this.view.cancelClicked = true;
        this.cancelViewInEditMode(this);
        this.view.cancelClicked = false;
      }
      if (!!PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.length === 0) {
        delete PubSub.tklHelpers;
      }

    },

    onMouseDownCancel: function (event) {
      this.mouseDownCancel = true;
      event.stopPropagation();
    },

    onKeyPress: function (event) {
     
    },

    onKeyDown: function (event) {
      this.escapePressed = false;
      this.tabPressed = false;
      if (event.keyCode === 27) { //escape
        if (this.view.getStatesBehavior().isStateWrite()) { // catch only in write state
          event.preventDefault();
          event.stopPropagation();
          this.escapePressed = true;
          if (this.view.mode !== 'writeonly') {
            this.cancelViewInEditMode(this);
          } else if (this.view.mode === 'writeonly') {
            this.trySetValue();
          }
          if (!this.isDropDownOpen()) {
            this.setViewReadOnlyAndLeaveEditMode(true, true);
          }
        }

      } else if (event.keyCode === 113) {
        if (this.view.getStatesBehavior().isStateRead()) {
          this.setViewStateWriteAndEnterEditMode();
        } else if (this.view.getStatesBehavior().isStateWrite()) {
          if ((this.view.getOldValue() !== null ?
               this.view.getOldValue().toString() : '') !==
              this.view.getEditValue()) {
            this.changeChildrenValues(this.view.childTKLViews);
          }
          this.validateRelatedFields();
          this.trySetValueAndLeaveEditMode(true, true); // validate and focus
        }
      } else if (event.keyCode === 9) { // tab    
        if (this.view.alpacaField && this.view.alpacaField.options.mode === "create") {
          var e = $.Event('tab:content:field:changed');
          this.view.$el.trigger(e);
        }
        var currentViewMode = this.view.options.mode ||
                              (this.view.alpacaField && this.view.alpacaField.options.mode);
        if (currentViewMode !== 'create' &&
            this.view.getStatesBehavior().isStateWrite()) {

          this.moveTab(event);
        }
        this.tabPressed = true;
      }

      return;
    },

    _updateTabableElements: function (event) {
      this.tabableElements.length = 0;
      var form = this.view.alpacaField ? this.view.alpacaField.containerItemEl.closest('.cs-form') :
                 this.view.$el.closest('.cs-form');
      this.tabableElements = form.find(this.tabContentSelectors).filter(function (index, el) {
        var retVal = true;
        if (!!$(event.target).closest('.cs-form-set')[0]) {
          retVal = ($(event.target).closest('.cs-form-set')[0] ===
                    $(el).closest('.cs-form-set')[0]);
        } else if ($(el).is(':checkbox')) {
          retVal = false;
        }
        return retVal;
      });
    },
    moveTab: function (event) {
      this._updateTabableElements(event);
      var currentTabPosition = $(this.tabableElements).index(event.target),
          skip               = ((currentTabPosition === this.tabableElements.length - 1) ||
                                (event.shiftKey && currentTabPosition === 0)) && this.view.mode ===
                                                                                 'writeonly';
      if (event.shiftKey) {
        if (currentTabPosition > 0) {
          currentTabPosition -= 1;
        } else {
          currentTabPosition = (this.tabableElements.length - 1);
        }
      } else {
        if (currentTabPosition >= (this.tabableElements.length - 1)) { //last element of array
          currentTabPosition = 0;
        } else {
          currentTabPosition += 1;
        }
      }

      if (!skip) {  //skip if it is add category mode
        this.tabableElements[currentTabPosition].focus();
        event.preventDefault();
        event.stopPropagation();
      }
      return this.tabableElements[currentTabPosition];
    },

    _showApplyAll: function (event) {
      var applyAllIcon = this.$el.find(".icon-container");
      if (applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon[0].classList.remove("binf-hidden");
        applyAllIcon.removeAttr("data-cstabindex");
        applyAllIcon.removeAttr("tabindex");
      }
      if (!!this.view.options.alpaca && this.view.options.alpaca.options.mode === "create" &&
          this.view.$el.closest('.csui-general-form').length === 0) {
        var iconEl = this.$(event.target).parents('.cs-field-write').parent().find(
            '.csui-icon.apply-all');
        var displayedApplyButton = this.$el.closest('.cs-metadata-properties').find(
            '.csui-icon.apply-all').not('.binf-hidden');
        displayedApplyButton = displayedApplyButton.filter(
            function (index, applybutton) {
              applybutton = (applybutton !== iconEl[0]) ? applybutton : undefined;
              return applybutton;
            });
        if (!!displayedApplyButton && displayedApplyButton.length > 0) {
          displayedApplyButton['addClass']('binf-hidden');
          displayedApplyButton.parent().addClass('binf-hidden');
        }
        if (iconEl.hasClass('binf-hidden')) {
          iconEl.removeAttr('style');
          iconEl.removeClass('binf-hidden');
          iconEl.prop('tabindex', "0");
          if (iconEl.parent().hasClass('binf-hidden')) {
            iconEl.parent().removeClass('binf-hidden');
          }
          var tabEvent = $.Event('tab:content:field:changed');
          this.view.$el.trigger(tabEvent);
        }
      }
    },

    _hideApplyAll: function (e) {
      if (this.$el && this.$el.find(".apply-all").not(".binf-hidden").length === 0) {
        var applyAllElem = document.querySelectorAll(".cs-form .apply-all:not(.binf-hidden)");
        if (applyAllElem.length > 0) {
          applyAllElem[0].classList.add("binf-hidden");
        }
      } else if (this.escapePressed) {
        var applyAllIcon = this.$el.find(".icon-container");
        applyAllIcon[0].classList.add("binf-hidden");
        applyAllIcon.attr("data-cstabindex", -1);
        applyAllIcon.attr("tabindex", -1);
      }
    },

    _updateTabPositionFocus: function (e) {
      var elems, arrElm, elm, elemLength, focusPosition;
      elems = $(document.querySelectorAll('.binf-tab-content')).children();
      arrElm = elems.find('input, textarea, button.binf-dropdown-toggle');
      elemLength = arrElm.length;
      focusPosition = 0;
      while (focusPosition < elemLength) {
        elm = arrElm[focusPosition];
        if (elm &&
            $(elm).is($(e.currentTarget).find('input,textarea,button:not(:disabled)').first())) {
          break;
        }
        focusPosition++;
      }
      if (focusPosition <= elemLength) {
        $(arrElm[focusPosition + 1]).focus();
      }
    },

    showAppliedTick: function (e, callback) {
      var toggleIcon = e.target;
      toggleIcon.callback = callback;
      toggleIcon.eve = e;
      $(toggleIcon).fadeOut(100, function () {
        $(this).removeClass();
        $(this).addClass("csui-icon applied_done");
        $(this).fadeIn(100, function () {
          setTimeout(function (self) {
            $(self).fadeOut(800, function () {
              $(this).removeClass();
              $(this).addClass("csui-icon apply-all binf-hidden");
              this.callback(this.eve);
            });
          }, 1000, this);
        });
      });
      $(".metadata-sidebar .metadata-sidebar-fadeout").fadeOut(2000, function () {
        $(".metadata-sidebar .cs-list-group .arrow-overlay").removeClass(
            "metadata-sidebar-arrow-overlay");
        $(".metadata-sidebar .cs-list-group").removeClass("metadata-sidebar-cs-list-group");
        $(this).remove();
      });
    },

    onApplyAllClicked: function (e) {

      if ((e.type === 'keydown' && e.keyCode === 13) || (e.type === 'mousedown')) {
        if (!!this.view.selectField) {
          if (this.view.trySetValue()) {
            this.$el.removeClass('cs-formfield-invalid');
          } else {
            this.$el.addClass('cs-formfield-invalid');
          }
        }
        setTimeout(function (self) {
          if ($(e.currentTarget).parents(".alpaca-container-item") &&
              $(e.currentTarget).parents(".alpaca-container-item").find(
                  ".cs-formfield-invalid").length === 0) {
            var value = self.view.getValue();
            if (value instanceof Object) {
              value = value.id;
            }
            var data = {
              fieldvalue: value === null ? "" : value.toString(),
              fieldpath: self.view.alpacaField && self.view.alpacaField.name,
              action: self.showAppliedTick,
              fieldevent: e,
              callback: self._updateTabPositionFocus
            };
            $(".metadata-sidebar .cs-list-group").addClass("metadata-sidebar-cs-list-group");
            $(".metadata-sidebar .cs-list-group .arrow-overlay").addClass(
                "metadata-sidebar-arrow-overlay");
            $("<div/>", {class: 'metadata-sidebar-fadeout'}).appendTo(
                $(".metadata-sidebar .cs-list-group"));
            var event = $.Event('click:applyAll');
            _.extend(event, data);
            self.$el.trigger(event);
            if (!!self.view && self.view.alpacaField && self.view.alpacaField.type === "tkl") {
              var checkParents = function (view) {

                if (view.parentViews.length > 0) {
                  _.each(view.parentViews, function (parent) {
                    if (!!self.view.isMultiFieldView(parent)) {
                      data.fieldpath = parent.propertyId;
                      data.fieldvalue = parent.getValue();
                      _.extend(event, data);
                      self.$el.trigger(event);
                      checkParents(parent.children[0].fieldView);
                    }
                    else {
                      data.fieldpath = !!parent.alpacaField ? parent.alpacaField.name :
                                       parent.view.field.name;
                      data.fieldvalue = parent.getValue() instanceof Object ? parent.getValue().id :
                                        parent.getValue().toString();
                      _.extend(event, data);
                      self.$el.trigger(event);
                      checkParents(parent);
                    }
                  });
                }
                return;
              };
              checkParents(self.view);

              var checkChildren = function (view) {
                if (view.children.length > 0) {
                  _.each(view.children, function (child) {
                    if (!!self.view.isMultiFieldView(child)) {
                      data.fieldpath = child.propertyId;
                      data.fieldvalue = child.getValue();
                      _.extend(event, data);
                      self.$el.trigger(event);
                      checkParents(child.children[0].fieldView);
                    }
                    else {
                      data.fieldpath = !!child.alpacaField ? child.alpacaField.name :
                                       child.view.field.name;
                      data.fieldvalue = child.getValue() instanceof Object ? child.getValue().id :
                                        child.getValue().toString();
                      _.extend(event, data);
                      self.$el.trigger(event);
                      checkChildren(child);
                    }

                  });
                }
                return;
              };
              checkChildren(self.view);
            }
          }
        }, 100, this);
      }

    },

    onChangeWriteField: function (event) {
      if ((!this.isIE11 && event.type === "keypress")) {
        return;
      }
      if (this.isIE11 && event.type === "input" &&
          (this.tabPressed === undefined || this.tabPressed)) {
        return;

      }
      if (this.view.getStatesBehavior().state === "write") {
        this._showApplyAll(event);
        setTimeout(_.bind(this.adjustSetRows, this), 100);
      }
      if (this.escapePressed && this.view.getStatesBehavior().state === "write") {
        this._hideApplyAll(event);
      }
      return;
    },

    onFocusInWrite: function (event) {
      this.checkAndScrollElemToViewport(event.currentTarget);
      if (this.isIE11) {
        if (this.ui.writeField.val() === "") {
          this.tabPressed = undefined;
        } else if (this.ui.writeField.val() === undefined) {
          this.tabPressed = undefined;
        } else {
          this.tabPressed = false;
        }
      }
      this._hideApplyAll(event);
      return false; //prevent IE scroll on focus of partial DOM el      
    },

    onFocusOutWrite: function (event) {
        
    },

    validateRelatedFields: function () {
      var view, isValid = true;
      if (!!PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.length > 0
          && this.view.childTKLViews.length || this.view.parentViews.length) { //validateRelatedFields
        for (var index = 0; index < PubSub.tklHelpers.viewsInWriteMode.length;
             index++) {
          view = PubSub.tklHelpers.viewsInWriteMode[index];

          if (PubSub.tklHelpers.viewsInWriteMode[index] !== this.view) {
            if (isValid) {
              isValid = view.alpacaField.setValueAndValidate(view.getEditValue(), true);
            } else {
              view.alpacaField.setValueAndValidate(view.getEditValue(), true); //validate all
            }
          }
        }
      }
      return isValid;
    },

    isCancelClicked: function (currentView, event) {
      var isClicked   = false || (event && event.relatedTarget &&
                                  $(event.relatedTarget).hasClass('csui-icon-edit')),
          zombieViews = [];

      for (var i = 0; PubSub.tklHelpers && i < PubSub.tklHelpers.viewsInWriteMode.length; i++) {
        var view = PubSub.tklHelpers.viewsInWriteMode[i];
        if (view.$el.is(':visible')) {
          if (this.isMultiFieldView(view)) {
            if (view.alpacaField.parent.cancelClicked) {
              isClicked = true;
              break;
            }
          } else {
            if (view.getEditableBehavior().mouseDownCancel) {
              isClicked = true;
              break;
            }
          }
        } else {
          zombieViews.push(view);
        }
      }
      if (PubSub.tklHelpers && zombieViews.length) {
        PubSub.tklHelpers.viewsInWriteMode = PubSub.tklHelpers.viewsInWriteMode.filter(
            function (view) {
              return zombieViews.indexOf(view) === -1;
            });
      }
      return isClicked || (currentView && currentView.cancelClicked);
    },

    getFieldIndex: function (view) {    //can't depend on dataId as it changes in mv
      if (view.alpacaField && view.alpacaField.options.isMultiFieldItem &&
          !!view.alpacaField.parent.schema.maxItems &&
          view.alpacaField.parent.schema.maxItems !== 1) {
        return view.alpacaField.parent.children.indexOf(view.alpacaField);
      }
    },

    getRowIndex: function (alpacaField) {
      alpacaField || (alpacaField = this.view.alpacaField.parent);
      if (!this.isMultiFieldView(alpacaField)) {
        alpacaField = alpacaField.alpacaField.parent;
      }
      var setRow = alpacaField.parent;
      return setRow && setRow.parent ? setRow.parent.children.indexOf(setRow) : -1;
    },

    changeChildrenValues: function (children, parent, noReset) {
      var index, childViews,
          view        = !!this.options.dataId ? this : this.view,
          resetToNone = false,
          isInsideSet = view.options.dataId.indexOf('x') !== -1 &&
                        view.options.dataId.match(/x/g).length === 1;
      _.each(children, function (child) {
        if (isInsideSet) {
          if (this.getEditableBehavior().getRowIndex() !== 
            this.getEditableBehavior().getRowIndex(child)) {
            return;
          }
        }
        if (this.getEditableBehavior().isMultiFieldView(this)) { //mv parent
          index = this.getEditableBehavior().getFieldIndex(this);
          childViews = this.getEditableBehavior().normalizeViews(child);
          if (isInsideSet && (parseInt(this.options.dataId.split('_')[2]) !==
                              parseInt(childViews[0].options.dataId.split('_')[2]))) {
            return;
          }
          if (childViews[0].alpacaField.options.isMultiFieldItem) { //mv child
            childViews.forEach(function (child) {
              child.getEditableBehavior().changeChildrenValues(child.children, child, false);
              child.valuesPulled = false;
            });

            if (!!childViews[index]) {
              child = childViews[index];
              resetToNone = noReset === undefined || noReset;
              this.getEditableBehavior().changeChildrenValues(child.children, child);
            }
          } else {  //non mv child
            if (index === 0) {
              child = childViews[index];
              resetToNone = true;
              this.getEditableBehavior().changeChildrenValues(child.children, child);
            }
          }
          if (resetToNone) {
            child.valuesPulled = false;
            child.ui.writeField.val('');
            child.setValue('', true);
            child.needRerender = true;
            child.options.enum.length = 0;
            child.trigger('tkl:refresh');
          }
        } else {  //non mv parent
          childViews = this.getEditableBehavior().normalizeViews(child);
          if (isInsideSet && (parseInt(this.options.dataId.split('_')[2]) !==
                              parseInt(childViews[0].options.dataId.split('_')[2]))) {
            return;
          }
          var that = this;
          resetToNone = noReset === undefined || noReset;
          childViews.forEach(function (child) {
            that.getEditableBehavior().changeChildrenValues(child.children, child, noReset);
            child.valuesPulled = false;
            if (resetToNone) {
              child.isValidTKLState = true;
              if (!child.options.alpacaField.isRequired()) {
                child.$el.parents('.binf-form-group.alpaca-field').removeClass(
                    'binf-has-error alpaca-invalid');
                child.$el.removeClass('cs-formfield-invalid');
              }
              else {
                child.isValidTKLState = false;
              }
              child.$el.parents('.binf-form-group.alpaca-field').find(
                  '.binf-help-block.alpaca-message.alpaca-message-custom').hide();
              child.setValue('');
              child.options.alpaca.schema.enum.length = 0;
              child.trigger('tkl:refresh');
            }
          });
        }
      }, parent || view);
    },

    isRelatedFieldInFocus: function (relTarget) {
      relTarget = relTarget || document.activeElement;
      if (PubSub.tklHelpers) {
        return PubSub.tklHelpers.viewsInWriteMode.some(function (fieldView) {
          return fieldView.ui.writeField[0] === relTarget;
        });
      } else {
        return $.contains(this.view.$el[0], relTarget);
      }
    },

    normalizeViews: function (view) {
      var normalized = [];
      if (!!view.isTKLField || view.isNonTKLField) { //view == non mv
        normalized.push(view);
      } else {
        if (this.isMultiFieldView(view)) {
          view.children.map(function (child) {
            normalized.push(child.fieldView);
          });
        } else {
          normalized.push(view.children[0].fieldView);
        }
      }
      return normalized;
    },

    onFocusOutWriteArea: function (event) {
      var el = $(event.delegateTarget);
      if (base.isLandscape() && el.find('.binf-datetimepicker-widget').length > 0) {
        el.find('.binf-datetimepicker-widget').hide();
      }
    },

    onFocusInRead: function (event) {
      this.checkAndScrollElemToViewport(event.currentTarget);
      this._showEditIcon();
    },

    actionOnFocusIn: function(event) {
      this.checkAndScrollElemToViewport(event.currentTarget);
    },

    checkAndScrollElemToViewport: function(elem) {
      base.checkAndScrollElemToViewport(elem);
    },

    onFocusOutRead: function (e) {
      if (!this.view.isBooleanField) {
        e.stopPropagation();
      }

      if (this.view.getStatesBehavior().isReadOnly() ||
          this.view.getStatesBehavior().isWriteOnly()) {
        return;
      }
      this._hideEditIcon();
      if (this.$el.closest('.alpaca-container-item-last').length > 0) {
        var bulkEditIconContainer = this.$el.closest('.alpaca-field-array').find(
            '.csui-array-bulk-edit-noset').not('.binf-hidden');
        bulkEditIconContainer.addClass('binf-hidden');
      }
      clearTimeout(this.mouseOverTimeout);
      this.mouseOverTimeout = null;
      return;
    },

    onMouseOverRead: function () {
      if (this.view.getStatesBehavior().isReadOnly()) {
        return;
      }

      if (this.options.mode !== 'create' && !this.mouseOverTimeout &&
          document.querySelectorAll('.cs-form .cs-formfield-invalid').length === 0) {
        this.mouseOverTimeout = setTimeout(_.bind(this._showEditIcon, this), 300);
      }
    },

    onMouseOutRead: function () {
      if (!this.hasReadFocus() && !this.view.getStatesBehavior().isWriteOnly()) {
        this._hideEditIcon();
        clearTimeout(this.mouseOverTimeout);
        this.mouseOverTimeout = null;
      }
      return;
    },

    onEditIconClicked: function (e) {
      e.stopImmediatePropagation();
      this.setViewStateWriteAndEnterEditMode();

    },

    onReadAreaClicked: function (e) {
      if (this.view.isBooleanField) {
        return false;
      }
      if (this.options.mode !== 'create' &&
          document.querySelectorAll('.cs-form .cs-formfield-invalid').length === 0) {
        if (this.view.getStatesBehavior().isReadOnly() &&
            !(this.view.alpacaField && this.view.alpacaField.options &&
            this.view.alpacaField.options.type === 'url'))  {
          return false;
        }

        var editIconClicked = e.target.classList.contains("icon-edit");
        if (editIconClicked || this.view.allowEditOnClickReadArea(e)) {
          e.stopImmediatePropagation();
          e.preventDefault();
          this.setViewStateWriteAndEnterEditMode();
        }
      } else {
        document.querySelector('.cs-form .cs-formfield-invalid input, .cs-form' +
                               ' .cs-formfield-invalid .cs-field-write button').focus();
        return false;
      }
    },

    onMouseupRead: function (e) {
      e.stopPropagation();
      e.preventDefault();
      this.view.ui.readField.focus();
    },

    setCheckShowEditIcon: function () {
      this.checkShowEditIcon = setInterval(_.bind(this.checkShowEditIcon, this), 10);
    },

    unsetCheckShowEditIcon: function () {
      clearInterval(this.checkShowEditIcon);
    },

    checkShowEditIcon: function () {
      if (this.view.getStatesBehavior().isStateRead()) {
        if (this.hasReadFocus()) {
        }
      }
    },

    buildHelpers: function () {  //helpers will be destroyed in read mode
      if (!PubSub.tklHelpers) {
        PubSub.tklHelpers = {};
        PubSub.tklHelpers.viewsInWriteMode = [];
      }
      this._updateViewsInWriteMode(this.view);

      if (!PubSub.tklHelpers.tabInView) {
        PubSub.tklHelpers.tabInView = this.view;
      }
    },

    setViewStateWriteAndEnterEditMode: function (childFocus) {
      this.view.cancelClicked = false;
      if (!!this.view.formView) {
        if (!this.view.formView.isDataUpdating) {
          this.isEventPending = false;
        }
        if (this.view.formView.isDataUpdating) {
          if (!this.view.formView.options.metadataView.blockingView.$el.is(':visible')) {
            this.view.formView.options.metadataView.blockActions();
            this.isEventPending = true;
            this.view.formView.triggerMethod('request:processing', this.view);
          }
          return false;
        }
      }
      if (this.view.getStatesBehavior().isReadOnly()) {
        return;
      }
      var focus    = childFocus === false ? childFocus : true,
          validate = false; //Don't validate on turning field to edit mode
      this.view.getStatesBehavior().setStateWrite(validate, focus);
      if (base.isLandscape() && this.$el.find('.icon-date_picker').length > 0) {
        this.view.$el.find('.icon-date_picker').focus();
      }
      this.view.handleToggle && this.view.handleToggle();
      if (this.mode !== 'writeonly') {

        var children = !!this.view.alpacaField && this.view.alpacaField.type === "tkl" ?
                       this.view.children :
                       this.view.childTKLViews;

        children.map(function (view) {
          this.buildHelpers();
          if (!this.isMultiFieldView(view)) {
            if (view.getStatesBehavior().state !== 'write') {
              if (view.isMultiFieldView(view)) {
                view.alpacaField.parent._showItemsInWriteMode();
              } else {
                view.getEditableBehavior().setViewStateWriteAndEnterEditMode(false);
              }
            }
          } else {
            view = view._showItemsInWriteMode ? view : view.alpacaField.parent;
            view._showItemsInWriteMode();
            view.getFieldEl().find('.csui-array-bulk-edit').removeClass('binf-hidden');
            view.getFieldEl().find(".csui-bulk-edit-cancel").removeClass("binf-hidden");
            view.getFieldEl().find(".csui-bulk-edit-submit").removeClass("binf-hidden");
            view.getFieldEl().find(".csui-bulk-edit").addClass("binf-hidden");
          }
        }, this);
      }
      this.view._beforeTurnsToWriteMode && this.view._beforeTurnsToWriteMode();

      return;
    },

    trySetValueAndLeaveEditMode: function (validate, focus) {
      var oldValue = this.view.getOldValue() !== null && this.view.getOldValue() !== undefined ?
                     this.view.getOldValue().toString() : '';
      this.changeChildrenValues(this.view.childTKLViews, this.view, oldValue !== this.view.getEditValue());
      var bValueValid = true,
          children    = PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.length ?
                        PubSub.tklHelpers.viewsInWriteMode : this.view.childTKLViews,
          self        = this;
      children.map(function (view) {
        if (view !== self.view) {
          bValueValid = view.alpacaField &&
                        view.alpacaField.setValueAndValidate(view.getEditValue(), true) &&
                        bValueValid;
        }
      });
      if (bValueValid && this.trySetValue()) {
        this.setViewReadOnlyAndLeaveEditMode(validate, focus);
      }
    },

    setViewReadOnlyAndLeaveEditMode: function (validate, focus) {
      if (this.view.getStatesBehavior().isWriteOnly()) {
        return;
      }
      this.view._beforeTurnsToReadMode && this.view._beforeTurnsToReadMode();
      this.view.getStatesBehavior().setStateRead(focus);

      var children = PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.length ?
                     PubSub.tklHelpers.viewsInWriteMode : this.view.childTKLViews,
          cancelClicked, childView;
      if (!!children && children.length > 0) {
        cancelClicked = this.isCancelClicked(this.view.alpacaField.parent) || this.escapePressed;
        for (var i = children.length - 1; i >= 0; i--) {
          childView = children[i];
          if (childView) {
            if (this.isMultiFieldView(childView)) {
              childView = !childView.alpacaField ? childView : childView.alpacaField.parent;
              if (cancelClicked) {
                childView.getFieldEl().find('.csui-bulk-edit-cancel').trigger('click');
                childView.cancelClicked = false;
                if (this.view.alpacaField.parent) {
                  this.view.alpacaField.parent.cancelClicked = false;
                }
              } else {
                (!!childView.children[0] && childView.children[0].type === "tkl") ?
                childView._doBulkSubmitActionTKL(true) : childView._doBulkSubmitAction();
              }
            } else {
              if ((childView.alpacaField.parent.cancelClicked || this.escapePressed) &&
                  childView.getStatesBehavior().state === "write") {
                childView.getEditableBehavior().escapePressed = false;
                childView.cancelClicked = false;
                childView.getEditableBehavior()._resetOldValue();
                if (childView.alpacaField.type === 'tkl') {
                  childView.isValidTKLState = true;
                }
                childView.alpacaField.refreshValidationState();
                childView.$el.removeClass('cs-formfield-invalid');
              }
              if (childView.isTKLField) {
                childView.oldVal = childView.curVal;
              }
              childView.getStatesBehavior().setStateRead(focus);
            }
          }
        }
      }
      this.view.cancelClicked = false;

      return;
    },

    trySetValue: function () {
      var bValueValid = this.view.trySetValue ? this.view.trySetValue() :
                        this._trySetValue();
      this.view.isValidField = bValueValid;
      return bValueValid;
    },

    _showCancelIcon: function () {
      this.ui.cancelIcon.show();
    },

    _hideCancelIcon: function () {
      this.ui.cancelIcon.hide();
    },

    _showEditIcon: function () {
      if (this.view.getStatesBehavior().isReadOnly()) {
        return;
      }
      if (!this._isEditIconVisible()) {
        this.ui.editIcon.removeClass('binf-hidden');
      }
    },

    _hideEditIcon: function () {
      this.ui.editIcon.addClass('binf-hidden');

      return;
    },

    _isEditIconVisible: function () {
      if (this.view.getStatesBehavior().isStateWrite()) {
        return false;
      }
      var bEditVisible = !this.ui.editIcon.hasClass('binf-hidden');
      return bEditVisible;
    },

    _isCancelIconVisible: function () {
      var bCancelVisible = this.ui.cancelIcon.is(':visible');
      return bCancelVisible;
    },

    hasReadFocus: function () {
      var bHasFocus = this.ui.readField.is(':focus');
      return bHasFocus;
    },

    hasReadHover: function () {
      var bHasFocus = this.ui.readField.is(':hover');
      return bHasFocus;
    },

    hasWriteFocus: function () {
      var bHasFocus = this.ui.writeField.is(':focus');
      return bHasFocus;
    },

    _updateViewsInWriteMode: function (view) {
      setTimeout(function () {
        if (!PubSub.tklHelpers) {
          PubSub.tklHelpers = {};
          PubSub.tklHelpers.viewsInWriteMode = [];
        }
        if (!view.isCustomView && PubSub.tklHelpers.viewsInWriteMode.indexOf(view) === -1) {
          view.cancelClicked = false; // fix for hybrid tkl switching between sa to mv
          if (view.alpacaField.parent) {
            view.alpacaField.parent.cancelClicked = false;
          }
          PubSub.tklHelpers.viewsInWriteMode.push(view);
        }
        if (!PubSub.tklHelpers.tabInView) {
          PubSub.tklHelpers.tabInView = view;
        }
      }, 151);
    },

    _trySetValue: function () {
      var editVal           = this.view.getEditValue() !== null &&
                              this.view.getEditValue() !== undefined ? this.view.getEditValue() :
                              "", // new value
          curVal            = this.view.getValue() !== null && this.view.getValue() !== undefined ?
                              this.view.getValue().toString() : "",  // old value
          bIsValid          = true,
          hasClassInvalid   = this.view.$el.hasClass('cs-formfield-invalid'),
          isReadyToSaveView = this.view.isReadyToSave(),
          isRequired        = this.view.alpacaField && this.view.alpacaField.schema.required,
          validate          = this.view.alpacaField && this.view.alpacaField.options.validate,
          writeonly         = this.view.mode === "writeonly",
          emptyField        = curVal === "";
      if (this.view.alpacaField && this.view.alpacaField.type === "otcs_user") {
        bIsValid = this.view.userPicked;
      }
      if (isReadyToSaveView && ((editVal !== curVal) || writeonly || hasClassInvalid ||
                                (!writeonly && isRequired && validate && emptyField))) {
        bIsValid = this.view.setValue(editVal, true);
        if (bIsValid) {
          PubSub.tklHelpers && PubSub.tklHelpers.viewsInWriteMode.map(function (view) {
            if (view.isTKLField) {
              view.oldVal = view.curVal;
              view.valuesPulled = false;
            }
          });
        }
        if (!bIsValid && this.view.ui.writeField.select) {
        }
      }
      return bIsValid;
    },

    _resetOldValue: function () {
      if (!this.view.resetOldValueAfterCancel()) {
        var curVal = this.view.getValue();
        if(this.view.userPicked !== false) {
          curVal = curVal instanceof Object ? curVal.display_name : curVal;
          this.ui.writeField.val(curVal);
        }
        if (this.view.userPicked !== undefined) {
          this.view.userPicked = true;
        }
      }
      if (this.$el.hasClass('cs-formfield-invalid')) {
        this.$el.removeClass('cs-formfield-invalid');
      }
      return;
    },

    adjustSetRows: function () {
      var scrollBar = this.$el.parents('.cs-form-set-container.csui-hoveredScrollable').find(
          '.csui-set-scroll-container-child');
      var targetRowEl = this.$el.parents().closest(
          '.cs-form-set-container.csui-hoveredScrollable .csui-scrollablecols');
      if ((scrollBar !== undefined) && (targetRowEl !== undefined)) {
        scrollBar.scrollLeft(targetRowEl.scrollLeft());
      }
    }

  });

  return FormFieldEditable2Behavior;

});


csui.define('css!pawdattributes/form/impl/fields/pawddocnumberfield/csformfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawddocnumberfield/csformfield.view',['csui/lib/underscore', 'csui/lib/jquery', 'csui/lib/backbone',
  'csui/lib/marionette', 'csui/utils/log',
  'pawdattributes/form/fields/pawddocnumberfield/csformfield.editable.behavior',
  'csui/controls/form/impl/fields/csformfield.states.behavior',
  'csui/controls/form/impl/array/csformarrayfield.editable.behavior',
  'csui/controls/form/impl/array/csformarrayfield.states.behavior',
  'csui/behaviors/default.action/default.action.behavior',
  'csui/controls/form/pub.sub',
  'i18n!csui/controls/form/impl/nls/lang',
  'css!pawdattributes/form/impl/fields/pawddocnumberfield/csformfield',
  'csui/lib/binf/js/binf'
], function (_, $, Backbone, Marionette, log, FormFieldEditable2Behavior, FormFieldStatesBehavior,
    FormArrayFieldEditable2Behavior, FormArrayFieldStatesBehavior, DefaultActionBehavior, PubSub,
    lang) {
  "use strict";

  var FormFieldView = Marionette.ItemView.extend({

    constructor: function FormFieldView(options) {
      this.options = options || {};
      if (!!options.model.attributes.options &&
          !!options.model.attributes.options.isMultiFieldItem) {
        this.behaviors = _.extend({
          FormFieldEditable: {
            behaviorClass: FormArrayFieldEditable2Behavior
          },
          FormFieldStates: {
            behaviorClass: FormArrayFieldStatesBehavior
          }
        }, this.behaviors);
      } else {
        this.behaviors = _.extend({
          FormFieldEditable: {
            behaviorClass: FormFieldEditable2Behavior
          },
          FormFieldStates: {
            behaviorClass: FormFieldStatesBehavior
          }
        }, this.behaviors);
      }

      Marionette.ItemView.apply(this, arguments);

      if (this.options.alpacaField !== undefined) {
        this.alpacaField = this.options.alpacaField;
      }
      if (!this.options.dataId) {
        this.options.dataId = this.options.id;
      }

      this.listenTo(this.model, 'change', this._render);
      this.listenTo(this.model, 'change', this._raiseValueChanged);

      var alpschema = this.model.attributes.schema;
      var alpoptions = this.model.attributes.options;
      if (alpschema) {
        if (alpschema.readonly) {
          this.mode = 'readonly';
          this.$el.addClass("cs-formfield-readonly");
        } else {
          if (alpoptions.setRequiredFieldsEditable) {
            this.mode = 'writeonly';
          } else {
            this.mode = 'read';
          }
        }
      } else {
        this.mode = this.options.mode || 'read';
        this.model.set('schema', {readonly: (this.options.mode === 'readonly')}, {silent: true});
      }

      this.curVal = this.oldVal = this.model.get('data');
    },

    behaviors: {
      DefaultAction: {
        behaviorClass: DefaultActionBehavior
      }
    },

    ui: {
      writeArea: '.cs-field-write',
      writeField: '.cs-field-write input',
      writeDateField: '.cs-field-write .csui-datefield-input',
      saveIcon: '.kpo-save-icon',
      readArea: '.cs-field-read',
      readField: '.cs-field-read button'
    },

    templateHelpers: function () {
      var data        = this.curVal,
          placeHolder = this._getPlaceHolder(),
          tooltip     = (!!this.options.alpaca && !!this.options.alpaca.schema &&
                         !!this.options.alpaca.schema.tooltip ? this.options.alpaca.schema.tooltip :
                         undefined) || data;

      return {
        emptyLabel: (this.mode == 'readonly' ) ? lang.noValueSet : placeHolder,
        hasData: data !== "" && data !== null,
        noValue: '',
        edit: lang.edit,
        cancel: lang.cancel,
        mode: this.mode,
        tooltip: tooltip,
        titleApplyAll: lang.titleApplyAll,
        datePickerIcon: lang.datePickerIcon
      };
    },

    className: 'cs-formfield',

    _render: function () {
      if (((!!this.alpacaField && this.alpacaField.options.mode !== "create") || (this.model.get("options") && this.model.get("options").mode !== "create")) && !this.silentRender) {
        this.render();
        this.isValidField = false;
      }
      setTimeout(_.bind(function () {
        var event = $.Event('tab:content:field:changed');
        this.$el.trigger(event);
      }, this), 100);
    },

    setMode: function (mode) {
      this.mode = mode;
      this.getStatesBehavior().state = undefined;
      return;
    },

    getOldValue: function () {
      return this.oldVal;
    },

    isMultiFieldView: function (view) {
      return (!view.isTKLField && !view.isNonTKLField) ||
             (view.alpacaField.options.isMultiFieldItem && !!view.alpacaField.parent &&
              !!view.alpacaField.parent.schema.maxItems &&
              view.alpacaField.parent.schema.maxItems > 1);
    },

    isReadyToSave: function () {
      return true;
    },

    getEditValue: function () {
      var val = this.ui.writeField.val();
      return val;
    },

    getValue: function () {
      var ret = this.model.get('data');
      return ret;
    },

    normalizeViews: function (view) {
      var normalized = [];
      if (!!view.isTKLField || view.isNonTKLField) { //view == non mv
        normalized.push(view);
      } else {
        if (this.isMultiFieldView(view)) {
          view.children.map(function (child) {
            normalized.push(child.fieldView);
          });
        } else {
          normalized.push(view.children[0].fieldView);
        }
      }
      return normalized;
    },

    getFieldIndex: function (view) {    //can't depend on dataId as it changes in mv
      if (view.alpacaField.options.isMultiFieldItem && !!view.alpacaField.parent.schema.maxItems &&
          view.alpacaField.parent.schema.maxItems !== 1) {
        return view.alpacaField.parent.children.indexOf(view.alpacaField);
      }
    },

    changeChildrenValues: function (children, parent, noReset) {

      var index, childViews,
          view        = !!this.options.dataId ? this : this.view,
          resetToNone = false,
          isInsideSet = view.options.dataId.indexOf('x') !== -1 &&
                        view.options.dataId.match(/x/g).length === 1;
      _.each(children, function (child) {
        if (this.isMultiFieldView(this)) { //mv parent
          index = this.getFieldIndex(this);
          childViews = this.normalizeViews(child);
          if (isInsideSet && (parseInt(this.options.dataId.split('_')[2]) !==
                              parseInt(childViews[0].options.dataId.split('_')[2]))) {
            return;
          }
          if (childViews[0].alpacaField.options.isMultiFieldItem) { //mv child
            childViews.forEach(function (child) {
              child.changeChildrenValues(child.children, child, false);
              child.valuesPulled = false;
            });

            if (!!childViews[index]) {
              child = childViews[index];
              resetToNone = noReset === undefined || noReset;
              this.changeChildrenValues(child.children, child);
            }
          } else {  //non mv child
            if (index === 0) {
              child = childViews[index];
              resetToNone = true;
              this.changeChildrenValues(child.children, child);
            }
          }
          if (resetToNone) {
            child.valuesPulled = false;
            child.setValue('');
            child.options.alpaca.schema.enum.length = 0;
            child.trigger('tkl:refresh');
          }
        } else {  //non mv parent
          childViews = this.normalizeViews(child);
          if (isInsideSet && (parseInt(this.options.dataId.split('_')[2]) !==
                              parseInt(childViews[0].options.dataId.split('_')[2]))) {
            return;
          }
          var that = this;
          childViews.forEach(function (child) {
            resetToNone = true;
            that.changeChildrenValues(child.children, child);
            if (resetToNone) {
              child.valuesPulled = false;
              child.isValidTKLState = true;
              if (!child.options.alpacaField.isRequired()) {
                child.$el.parents('.binf-form-group.alpaca-field').removeClass(
                    'binf-has-error alpaca-invalid');
                child.$el.removeClass('cs-formfield-invalid');
              }
              else {
                child.isValidTKLState = false;
              }
              child.$el.parents('.binf-form-group.alpaca-field').find(
                  '.binf-help-block.alpaca-message.alpaca-message-custom').hide();
              child.setValue('');
              child.options.alpaca.schema.enum.length = 0;
              child.trigger('tkl:refresh');
            }
          });
        }
      }, parent || view);
    },

    setValue: function (value, validate, silent) {
      var bIsValid = true;

      if (validate) {
        if (this.alpacaField) {
          this.oldVal = this.curVal;
          var defaultValidate = this.alpacaField.options.validate;
          if (!!this.alpacaField.options.inContainer) {
            var editVal = this.getEditValue();
            if (editVal != null && editVal.trim && editVal.trim()) {
              this.alpacaField.options.validate = true;
            } else {
              var arrayValidations = this.alpacaField.validation;
              for (var validation in arrayValidations) {
                if (arrayValidations[validation] !== undefined) {
                  arrayValidations[validation]["status"] = true;
                  arrayValidations[validation]["message"] = "";
                }
              }
            }
          }
          bIsValid = this.alpacaField.setValueAndValidate(value, validate);
          this.alpacaField.options.validate = defaultValidate;
        }
      }

      if (bIsValid) {
        this.$el.removeClass('cs-formfield-invalid');
        if (value !== this.curVal) {
          this.curVal = value;
        }
        this.model.set('data', value, {silent: !!silent} );
        this.$el.trigger($.Event('field:valid'),this);
      } else {
        this.$el.addClass('cs-formfield-invalid');
        var event = $.Event('field:invalid');
        this.$el.trigger(event,this);
      }

      return bIsValid;
    },

    validate: function (callback) {
      callback();
      return;
    },

    allowEditOnClickReadArea: function () {
      return true;
    },

    allowSaveOnEnter: function () {
      return true;
    },

    allowEditOnEnter: function () {
      return true;
    },

    setFocus: function () {
      if (this.ui.readField.is(':visible')) {
        this.ui.readField.focus();
      } else if (this.ui.writeField.is(':visible')) {
        this.ui.writeField.focus();
      }
      return;
    },

    setStateWrite: function (validate, focus) {
      if (!(this.childTKLViews.length || this.parentViews.length)) {
        this.setValue(this.curVal, validate);
      }

      var bRet = false;
      return bRet;
    },

    setStateRead: function (validate, focus) {

      var bRet = false;
      return bRet;
    },

    getEditableBehavior: function () {
      return this._behaviors[0];
    },

    getStatesBehavior: function () {
      return this._behaviors[1];
    },

    _raiseValueChanged: function () {
      var val = this._getChangeEventValue();
      var data = {
        fieldvalue: val,
        fieldid: this.options.dataId,
        fieldpath: this.options.path,
        targetfieldpath: this.options.path,
        fieldView: this
      };
      this.trigger('field:changed', data);
      PubSub.trigger(this.options.dataId + 'dependentattrchanged', this);
      var event = $.Event('field:changed');
      _.extend(event, data);
      this.$el.trigger(event);

      return;
    },

    _getChangeEventValue: function () {
      return this.getValue();
    },

    onKeyPress: function (event) {
      return false;
    },

    resetOldValueAfterCancel: function () {
      return false;
    },

    _getPlaceHolder: function () {
      var options = this.model.get('options'),
          schema  = this.model.get('schema');
      var label;
      if (options && options.placeholder) {
        label = options.placeholder;
      } else if (schema && schema.disabled) {
        label = lang.noValueSet;
      } else if (options) {
        switch (options.type) {
        case 'number':
        case 'integer':
          label = lang.alpacaPlaceholderNumber;
          break;
        case 'text':
        case 'textarea':
          label = lang.alpacaPlaceholderText;
          break;
        case 'time':
          label = lang.alpacaPlaceholderTime;
          break;
        case 'date':
          label = lang.alpacaPlaceholderDate;
          break;
        case 'datetime':
          label = lang.alpacaPlaceholderDateTime;
          break;
        case 'email':
          label = lang.alpacaPlaceholderEmail;
          break;
        case 'file':
          label = lang.alpacaPlaceholderFile;
          break;
        case 'password':
          label = lang.alpacaPlaceholderPassword;
          break;
        case 'phone':
          label = lang.alpacaPlaceholderPhone;
          break;
        case 'search':
          label = lang.alpacaPlaceholderSearch;
          break;
        case 'url':
          label = lang.alpacaPlaceholderUrl;
          break;
        case 'ipv4':
          label = lang.alpacaPlaceholderIPv4;
          break;
        case 'otcs_user_picker':
          label = lang.alpacaPlaceholderOTUserPicker;
          break;
        case 'otcs_member_picker':
          label = lang.alpacaPlaceholderOTUserGroupPicker;
          break;
        case 'otcs_user':
          label = this.model.get("schema").type === "otcs_user_picker" ?
                  lang.alpacaPlaceholderOTUserPicker : lang.alpacaPlaceholderOTUserGroupPicker;
          break;
        case 'otcs_node_picker':
          label = lang.alpacaPlaceholderOTNodePicker;
          break;
        default:
          label = lang.alpacaPlaceholderGeneric;
          break;
        }
        options.placeholder = label;
      }
      return label;
    }

  });

  return FormFieldView;

});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/impl/fields/pawddocnumberfield/nls/lang',{
  "root": true,
  "en-us": false,
  "en": false
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/impl/fields/pawddocnumberfield/nls/root/lang',{

  save:"Save"
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawddocnumberfield/pawddocnumberfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "  "
    + ((stack1 = ((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper))) != null ? stack1 : "")
    + "\r\n";
},"3":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "  <input type=\""
    + this.escapeExpression(((helper = (helper = helpers.inputType || (depth0 != null ? depth0.inputType : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"inputType","hash":{},"data":data}) : helper)))
    + "\" id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.maxLength : depth0),{"name":"if","hash":{},"fn":this.program(4, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1),{"name":"if","hash":{},"fn":this.program(6, data, 0),"inverse":this.program(8, data, 0),"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1),{"name":"if","hash":{},"fn":this.program(10, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.name : depth0),{"name":"if","hash":{},"fn":this.program(12, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.data : stack1),{"name":"each","hash":{},"fn":this.program(14, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers.each.call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.attributes : stack1),{"name":"each","hash":{},"fn":this.program(16, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    value=\""
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "\" "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnLabel : depth0),{"name":"if","hash":{},"fn":this.program(18, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(20, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(22, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaRequired : depth0),{"name":"if","hash":{},"fn":this.program(24, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "/>\r\n    \r\n    \r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode !== 'writeonly'",{"name":"xif","hash":{},"fn":this.program(26, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "  </div>\r\n";
},"4":function(depth0,helpers,partials,data) {
    var helper;

  return "maxlength=\""
    + this.escapeExpression(((helper = (helper = helpers.maxLength || (depth0 != null ? depth0.maxLength : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"maxLength","hash":{},"data":data}) : helper)))
    + "\"";
},"6":function(depth0,helpers,partials,data) {
    var stack1;

  return "placeholder=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.placeholder : stack1), depth0))
    + "\"\r\n         ";
},"8":function(depth0,helpers,partials,data) {
    var helper;

  return "placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"10":function(depth0,helpers,partials,data) {
    var stack1;

  return "size=\""
    + this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.size : stack1), depth0))
    + "\"";
},"12":function(depth0,helpers,partials,data) {
    var helper;

  return "name=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{},"data":data}) : helper)))
    + "\"";
},"14":function(depth0,helpers,partials,data) {
    var helper;

  return "data-"
    + this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"16":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.key || (data && data.key)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"key","hash":{},"data":data}) : helper)))
    + "=\""
    + this.escapeExpression(this.lambda(depth0, depth0))
    + "\"";
},"18":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-labelledby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnLabel || (depth0 != null ? depth0.idBtnLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnLabel","hash":{},"data":data}) : helper)))
    + "\" ";
},"20":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{},"data":data}) : helper)))
    + "\" ";
},"22":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.multiFieldLabel || (depth0 != null ? depth0.multiFieldLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"multiFieldLabel","hash":{},"data":data}) : helper)))
    + "\"";
},"24":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaRequired || (depth0 != null ? depth0.ariaRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaRequired","hash":{},"data":data}) : helper)))
    + "\"";
},"26":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(27, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"27":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(28, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"28":function(depth0,helpers,partials,data) {
    var helper;

  return "    <div class=\"icon-container\">\r\n      <div class=\"kpo-icon-save kpo-inline-icon kpo-save-icon\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.save || (depth0 != null ? depth0.save : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"save","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n    </div>\r\n";
},"30":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "      <a href=\""
    + this.escapeExpression(((helper = (helper = helpers.absUrl || (depth0 != null ? depth0.absUrl : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"absUrl","hash":{},"data":data}) : helper)))
    + "\" target=\"_blank\"\r\n          title=\""
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1),{"name":"if","hash":{},"fn":this.program(31, data, 0),"inverse":this.program(33, data, 0),"data":data})) != null ? stack1 : "")
    + "\"\r\n        "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(35, data, 0),"inverse":this.program(37, data, 0),"data":data})) != null ? stack1 : "")
    + ">\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(39, data, 0),"inverse":this.program(41, data, 0),"data":data})) != null ? stack1 : "")
    + "        </a>\r\n";
},"31":function(depth0,helpers,partials,data) {
    var stack1;

  return this.escapeExpression(this.lambda(((stack1 = (depth0 != null ? depth0.options : depth0)) != null ? stack1.anchorTitle : stack1), depth0));
},"33":function(depth0,helpers,partials,data) {
    var helper;

  return this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)));
},"35":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{},"data":data}) : helper)))
    + "\" ";
},"37":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n          aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"";
},"39":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"41":function(depth0,helpers,partials,data) {
    var helper;

  return "          <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"43":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "        <button title=\""
    + this.escapeExpression(((helper = (helper = helpers.tooltip || (depth0 != null ? depth0.tooltip : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"tooltip","hash":{},"data":data}) : helper)))
    + "\"\r\n        \r\n          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(44, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "\r\n          "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(35, data, 0),"inverse":this.program(46, data, 0),"data":data})) != null ? stack1 : "")
    + "        >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(48, data, 0),"inverse":this.program(50, data, 0),"data":data})) != null ? stack1 : "")
    + "        </button>\r\n";
},"44":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"46":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n                aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{},"data":data}) : helper)))
    + "\"\r\n";
},"48":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span>"
    + this.escapeExpression(((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"50":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{},"data":data}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{},"data":data}) : helper)))
    + "</span>\r\n";
},"52":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(53, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "");
},"53":function(depth0,helpers,partials,data) {
    var helper;

  return "      	<div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{},"data":data}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "<div class=\"cs-field-write\">\r\n  <div class=\"cs-field-write-inner\">\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.mode === 'writeonly'",{"name":"xif","hash":{},"fn":this.program(1, data, 0),"inverse":this.program(3, data, 0),"data":data})) != null ? stack1 : "")
    + "</div>\r\n<div class=\"cs-field-read\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n"
    + ((stack1 = (helpers.xif || (depth0 && depth0.xif) || helpers.helperMissing).call(depth0,"this.options && this.options.type === 'url'",{"name":"xif","hash":{},"fn":this.program(30, data, 0),"inverse":this.program(43, data, 0),"data":data})) != null ? stack1 : "")
    + "    </div>\r\n    <div class=\"icon-container\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(52, data, 0),"inverse":this.noop,"data":data})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
},"useData":true});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawddocnumberfield_pawddocnumberfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/pawddocnumberfield/pawddocnumberfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawddocnumberfield/pawddocnumberfield.view',['csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone', 
	'csui/lib/marionette',
	'pawdattributes/form/fields/pawddocnumberfield/csformfield.view',
	'csui/utils/url',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
	'i18n!pawdattributes/form/impl/fields/pawddocnumberfield/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawddocnumberfield/pawddocnumberfield',
	'csui/utils/base',
	'csui/controls/globalmessage/globalmessage',
	'css!pawdattributes/form/impl/fields/pawddocnumberfield/pawddocnumberfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, 
													$, 
													Backbone, 
													Marionette, 
													FormFieldView, 
													Url, 
													ConnectorFactory, 
													lang,
													langCust, 
													template,
													base,
													GlobalMessage
												) {
  "use strict";
  
  var PAWDStringDocNumberFieldView = FormFieldView.extend({

    constructor: function PAWDStringDocNumberFieldView(options, view ) {
      
      FormFieldView.apply(this, arguments);
      
      this.node = this.options.alpacaField.connector.config.formView.node;
      this.ajaxConnector = this.options.alpacaField.connector.config.formView.node.connector;
      this.originatingView = this.options.alpacaField.connector.config.formView.options.originatingView;
      
      var isUrlField = !!options.model.get("options") && !!options.model.get("options").type &&
                       options.model.get("options").type === 'url';
      if (isUrlField) {
        var dstr = this.model.get('data');

        if (this.mode === 'read' && !!this.getUpdatedUrlWithPatterns(this.model.get('data'))) {
          this.curVal = this.getUpdatedUrlWithPatterns(this.model.get('data'));
        }
      }
    },
    events: {
      'keypress @ui.readField': 'onKeyPressRead'
      ,'click @ui.saveIcon': 'onSaveIconClicked'
      ,'keypress': 'onSaveByEnter'
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    getAbsoluteUrl: function(curVal) {
      var updatedData = curVal;
      if (PAWDStringDocNumberFieldView.urlFuncProtocolPattern.test(curVal)) {
        this.connector = this.options.context.getObject(ConnectorFactory);
       updatedData = Url.combine(
            this.connector.connection.url.replace("/api/v1", "") + this.curVal);
      }
      return updatedData;
    },
    getV2UrlPrefix: function() {
        var connector = this.options.alpacaField.connector.config.context.getObject(ConnectorFactory);
        var updatedData = Url.combine(connector.connection.url.replace("/api/v1", "/api/v2"));
        return updatedData;
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          absUrl                 = '',
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      absUrl = this.getAbsoluteUrl(data);
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        absUrl: absUrl,
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength,
        save:langCust.save
      });
    },
    onShow:function(){
    	
    },
    onSaveByEnter: function (event) {
        if (event.keyCode === 13) { // enter
            this.onSaveIconClicked(event);
        }
    },
    onSaveIconClicked: function (event) {
        
        var nodeId = this.node.get('id')||0,
            parentId = this.node.get('parent_id')||0,
            oldValue = this.model.get('data'),
            value = this.getEditValue();
        this._blockActions();
        return this.ajaxConnector
        .makeAjaxCall({
          type: 'PUT',
          url: Url.combine(this.getV2UrlPrefix(), 'kponodes', 'SetDocNumber'),
          data: {
              'objID':nodeId,
              'parentID':parentId,
              'cacheID':0,
              'value':value
          }
        })
        .done(_.bind(function (response) {
          //this.getEditableBehavior().trySetValueAndLeaveEditMode(true, false);
          var value = this.getEditValue();
          this.formView.form.children.forEach(function (formField) {
              if( formField.type == "pawdstringdocnumber" ){
                  formField.setValue(value);
                  formField.refresh();
              }
          });
          this.trigger('forms:sync');
          // event for keyboard navigation
          var event = $.Event('tab:content:field:changed');
          this.options.metadataView &&
          this.options.metadataView.trigger('enable:active:item');
          this.$el.trigger(event);
          this.getStatesBehavior().setStateRead(false); // to turn in read mode 
        }, this))
        .fail(_.bind(function (jqxhr) {
          // We return back old values for all attributes of the form
          var preValues = this.formView.model.get('data');
          this.formView.form.children.forEach(function (formField) {
            formField.setValue(preValues[formField.propertyId]);
            formField.refresh();
          });
          var error = new base.Error(jqxhr);
          GlobalMessage.showMessage('error', error.message);
          this.trigger('forms:error');
        }, this))
        .always(_.bind(function () {
          this._unblockActions();
          this.trigger("request:completed", this.propagatedView);
        }, this));
        
         
    },
    
    _blockActions: function () {
        
        this.originatingView && this.originatingView.blockActions && this.originatingView.blockActions();
    },

    _unblockActions: function () {
        this.originatingView && this.originatingView.unblockActions && this.originatingView.unblockActions();
    },
      
    onKeyPressRead: function (event) {
      if (event.keyCode === 13
          && this.model.attributes.options && this.model.attributes.options.type === 'url') {
        window.open(this.model.attributes.data, '_blank');
      }
    },

    allowEditOnEnter: function () {
      var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    allowEditOnClickReadArea: function () {
	  var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      var bRet = true;
      if (this.model.attributes.options) {
        bRet = this.model.attributes.options.type !== 'url';
      }
      return bRet;
    },

    getEditValue: function () {
      var bIsUrl = this.model.attributes.options && (this.model.attributes.options.type === 'url');
      var val = this.ui.writeField.val();

      if (bIsUrl) {
        val = this.getUpdatedUrlWithPatterns(val);
      }

      return val;
    },

    getUpdatedUrlWithPatterns: function (urlValue) {
      if (!!urlValue && !PAWDStringDocNumberFieldView.urlFuncProtocolPattern.test(urlValue) &&
          !PAWDStringDocNumberFieldView.urlProtocolPattern.test(urlValue)) {
        urlValue = 'http://' + urlValue;
      }
      return urlValue;
    }

  }, {
    urlProtocolPattern: /^[a-z0-9]+:\/\//i,
    urlFuncProtocolPattern: /^\?func=[a-z0-9]/i
  } );

  return PAWDStringDocNumberFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawddocnumberfield/alpcsuipawddocnumberfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawddocnumberfield/pawddocnumberfield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDDocNumberField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDDocNumberField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdstringdocnumber', Alpaca.Fields.CsuiPAWDDocNumberField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdstringdocnumber', Alpaca.Fields.CsuiPAWDDocNumberField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDDocNumberField;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdclassificationpathfield/pawdclassificationpathfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return ((stack1 = ((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "");
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdclassificationpathfield_pawdclassificationpathfield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdclassificationpath/pawdclassificationpathfield.view',['csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone', 
	'csui/lib/marionette',
	'csui/controls/form/impl/fields/csformfield.view',
	'csui/utils/url',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawdclassificationpathfield/pawdclassificationpathfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, 
													$, 
													Backbone, 
													Marionette, 
													FormFieldView, 
													Url, 
													ConnectorFactory, 
													lang, 
													template
												) {
  "use strict";
  
  var PAWDClassificationPathFieldView = FormFieldView.extend({

    constructor: function PAWDClassificationPathFieldView(options) {
      FormFieldView.apply(this, arguments);

      var isUrlField = !!options.model.get("options") && !!options.model.get("options").type &&
                       options.model.get("options").type === 'url';
      if (isUrlField) {
        var dstr = this.model.get('data');

        if (!!dstr) {
          this.curVal = dstr;
        }
      }
    },
    
    getDisplayValue: function () {
      return this.getEditValue();
    },
    
    getAbsoluteUrl: function(curVal) {
      var updatedData = curVal;
      if (PAWDClassificationPathFieldView.urlFuncProtocolPattern.test(curVal)) {
        this.connector = this.options.context.getObject(ConnectorFactory);
       updatedData = Url.combine(
            this.connector.connection.url.replace("/api/v1", "") + this.curVal);
      }
      return updatedData;
    },
    
    getEditValue: function () {
        var bIsUrl = this.model.attributes.options && (this.model.attributes.options.type === 'url');
        var val = this.ui.writeField.val();

        if (bIsUrl) {
          val = this.getUpdatedUrlWithPatterns(val);
        }

        return val;
      },

      getUpdatedUrlWithPatterns: function (urlValue) {
        if (!!urlValue && !PAWDClassificationPathFieldView.urlFuncProtocolPattern.test(urlValue) &&
            !PAWDClassificationPathFieldView.urlProtocolPattern.test(urlValue)) {
          urlValue = 'http://' + urlValue;
        }
        return urlValue;
    },
      
    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          absUrl                 = '',
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      absUrl = this.getAbsoluteUrl(data);
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        absUrl: absUrl,
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    }
  }, {
    urlProtocolPattern: /^[a-z0-9]+:\/\//i,
    urlFuncProtocolPattern: /^\?func=[a-z0-9]/i
  } );

  return PAWDClassificationPathFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawdclassificationpath/alpcsuipawdclassificationpathfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawdclassificationpath/pawdclassificationpathfield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDClassificationPathField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDClassificationPathField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdclassificationpath', Alpaca.Fields.CsuiPAWDClassificationPathField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdclassificationpath', Alpaca.Fields.CsuiPAWDClassificationPathField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDClassificationPathField;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/pawdsystemnamefield/pawdsystemnamefield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return ((stack1 = ((helper = (helper = helpers.data || (depth0 != null ? depth0.data : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"data","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "");
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_pawdsystemnamefield_pawdsystemnamefield', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/pawdsystemname/pawdsystemnamefield.view',['csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone', 
	'csui/lib/marionette',
	'csui/controls/form/impl/fields/csformfield.view',
	'csui/utils/url',
	'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
	'hbs!pawdattributes/form/impl/fields/pawdsystemnamefield/pawdsystemnamefield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, 
													$, 
													Backbone, 
													Marionette, 
													FormFieldView, 
													Url, 
													ConnectorFactory, 
													lang, 
													template
												) {
  "use strict";
  
  var PAWDSystemNameFieldView = FormFieldView.extend({

    constructor: function PAWDSystemNameFieldView(options) {
      FormFieldView.apply(this, arguments);

      var isUrlField = !!options.model.get("options") && !!options.model.get("options").type &&
                       options.model.get("options").type === 'url';
      if (isUrlField) {
        var dstr = this.model.get('data');

        if (!!dstr) {
          this.curVal = dstr;
        }
      }
    },
    
    getDisplayValue: function () {
      return this.getEditValue();
    },
    
    getAbsoluteUrl: function(curVal) {
      var updatedData = curVal;
      if (PAWDSystemNameFieldView.urlFuncProtocolPattern.test(curVal)) {
        this.connector = this.options.context.getObject(ConnectorFactory);
       updatedData = Url.combine(
            this.connector.connection.url.replace("/api/v1", "") + this.curVal);
      }
      return updatedData;
    },
    
    getEditValue: function () {
        var bIsUrl = this.model.attributes.options && (this.model.attributes.options.type === 'url');
        var val = this.ui.writeField.val();

        if (bIsUrl) {
          val = this.getUpdatedUrlWithPatterns(val);
        }

        return val;
      },

      getUpdatedUrlWithPatterns: function (urlValue) {
        if (!!urlValue && !PAWDSystemNameFieldView.urlFuncProtocolPattern.test(urlValue) &&
            !PAWDSystemNameFieldView.urlProtocolPattern.test(urlValue)) {
          urlValue = 'http://' + urlValue;
        }
        return urlValue;
    },
      
    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          absUrl                 = '',
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      absUrl = this.getAbsoluteUrl(data);
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        absUrl: absUrl,
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    }
  }, {
    urlProtocolPattern: /^[a-z0-9]+:\/\//i,
    urlFuncProtocolPattern: /^\?func=[a-z0-9]/i
  } );

  return PAWDSystemNameFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/pawdsystemname/alpcsuipawdsystemnamefield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
	'pawdattributes/form/fields/pawdsystemname/pawdsystemnamefield.view',
	'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDSystemNameField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDSystemNameField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ){
    	  this.field.attr("hidden",true);
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdsystemname', Alpaca.Fields.CsuiPAWDSystemNameField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdsystemname', Alpaca.Fields.CsuiPAWDSystemNameField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDSystemNameField;
});

csui.define('pawdattributes/models/searchTypeItem',['csui/lib/backbone'//,
//'csui/models/mixins/resource/resource.mixin',
//'pawdattributes/models/server.adaptor.mixin'
], function ( Backbone//, 
              //ResourceMixin,
              //ServerAdaptorMixin
            ) {
    'use strict';

  var SearchTypeItemModel = Backbone.Model.extend({
    constructor: function SearchTypeItemModel( attributes, options) {
      Backbone.Model.prototype.constructor.call(this, attributes, options);
      //this.collection.comparator = options.comparator;
      //this.makeResource(options)
      //    .makeServerAdaptor(options);
      //this.comparator = function (item) {
      //  return item.get('name_formatted').toLowerCase();
      //}
    }
    
    //clone: function () {
    //  return new this.constructor(this.attributes, {
    //    connector: this.connector,
    //    comparator: this.comparator
    //  });
    //}
  });
  //ResourceMixin.mixin(SearchTypeItemModel.prototype);
  //ServerAdaptorMixin.mixin(SearchTypeItemModel.prototype);

  return SearchTypeItemModel;
});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    return " binf-disabled";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"member-info"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.disabled : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + " binf-pull-left\">\r\n  <span class=\"name binf-pull-left\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\">"
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "</span>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_searchtype_impl_searchTypeItem', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem.view',[
  'csui/lib/underscore',
  'csui/lib/jquery',
  'csui/lib/marionette',
  'csui/utils/base',  
  'hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem',
  'css!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker'
], function (_, $, Marionette, base, template) {

  var DictItemView = Marionette.ItemView.extend({

    template: template,
    tagName: 'div',
    className: 'kpo-picker-item',
    ui: {
    },

    templateHelpers: function () {
      return {
        'name': base.formatMemberName(this.model)
      };
    },

    constructor: function DictItemView(options) {
      options || (options = {});
      options.disabledMessage || (options.disabledMessage = '');
      Marionette.ItemView.prototype.constructor.call(this, options);
    },

    onRender: function () {

    },

    onDestroy: function () {
      
    }
  });

  return DictItemView;
});


csui.define('pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/searchTypePicker.lang',{
    "root": true,
    "en-us": false,
    "en": false
  });
csui.define('pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/root/searchTypePicker.lang',{
    placeholderDefault: 'Select search type ...',
    placeholderEnterDocumentName: 'Enter a document name ...',
    placeholderEnterNikName: 'Enter a nik name ...',
    placeholderEnterValue: 'Enter a value ...',
    invalidValue: 'Value is not selected',
    noResults: 'No results found',
    clearValue: 'Clear search value'
  });


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.ariaLabel || (depth0 != null ? depth0.ariaLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"ariaLabel","hash":{}}) : helper)))
    + "\"";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return "aria-describedby=\""
    + this.escapeExpression(((helper = (helper = helpers.idBtnDescription || (depth0 != null ? depth0.idBtnDescription : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"idBtnDescription","hash":{}}) : helper)))
    + "\" ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-required=\""
    + this.escapeExpression(((helper = (helper = helpers.isRequired || (depth0 != null ? depth0.isRequired : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"isRequired","hash":{}}) : helper)))
    + "\"";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"csui-control-dictrpicker select-search-type\" role=\"combobox\" aria-expanded=\"false\" aria-haspopup=\"true\">\r\n  <input  id=\""
    + this.escapeExpression(((helper = (helper = helpers.id_input || (depth0 != null ? depth0.id_input : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id_input","hash":{}}) : helper)))
    + "\" class=\"typeahead binf-form-control cs-search kpo-relative\" type=\"text\"\r\n          autocomplete=\"off\"\r\n          autocorrect=\"off\"\r\n          autocapitalize=\"none\"\r\n          aria-autocomplete=\"list\" \r\n          readonly "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.ariaLabel : depth0),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.idBtnDescription : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n    "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.isRequired : depth0),{"name":"if","hash":{},"fn":this.program(5, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + " placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholder || (depth0 != null ? depth0.placeholder : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholder","hash":{}}) : helper)))
    + "\"\r\n         aria-expanded=\"false\" role=\"combobox\">\r\n\r\n  <div class=\"typeahead cs-search-clear csui-icon formfield_clear\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\"\r\n       aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\" style=\"\" tabindex=\"0\"></div>\r\n       \r\n  <div class=\"typeahead cs-search-icon icon-sv-search\"></div>\r\n</div>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_searchtype_impl_searchTypePicker', t);
return t;
});
/* END_TEMPLATE */
;

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/empty.results',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<li class=\"dict-picker-no-results\">\r\n  "
    + this.escapeExpression(((helper = (helper = helpers.noresultsfound || (depth0 != null ? depth0.noresultsfound : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noresultsfound","hash":{}}) : helper)))
    + "\r\n</li>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_searchtype_impl_empty.results', t);
return t;
});
/* END_TEMPLATE */
;
csui.define('pawdattributes/dialogs/searchlinkeddocuments/searchtype/searchtype.view',[
    'csui/lib/underscore',
    'csui/lib/jquery',
    'csui/lib/marionette',
    'csui/lib/backbone',
    'csui/utils/base',
    'csui/utils/contexts/factories/connector',
    'pawdattributes/models/searchTypeItem',
    'csui/behaviors/keyboard.navigation/tabable.region.behavior',
    'pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem.view',  // View item drop-down list
    
    'i18n!pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/searchTypePicker.lang',
    'hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker',
    'hbs!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/empty.results',
    'css!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker',
    'csui/lib/bootstrap3-typeahead',
    'csui/lib/jquery.when.all'
  ], function (   _, $, 
                  Marionette, 
                  Backbone,
                  Base,
                  ConnectorFactory,
                  ItemModel,
                  TabableRegionBehavior, 
                  DictItemView,
                  lang, 
                  template, 
                  emptyTemplate
              ) {
  
    var SearchTypeView = Marionette.LayoutView.extend({
  
      template: template,
  
      templateHelpers: function () {
        var id2Use = this.options.id_input && this.options.id_input.length > 0 ?
                     this.options.id_input : _.uniqueId('csui-dictrpicker-input');
        return {
          placeholder: this.options.placeholder,
          id_input: id2Use,
          ariaLabel: this.options.ariaLabel ? this.options.ariaLabel : this.options.placeholder,
          idBtnDescription: this.options.descriptionId,
          clearValue: lang.clearValue,
          isRequired: this.options.isRequired
        };
      },
  
      ui: {
        dictrpicker: 'div.csui-control-dictrpicker',
        searchbox: 'input.typeahead',
        searchicon: '.typeahead.cs-search-icon',
        searchclear: '.typeahead.cs-search-clear'
      },
  
      behaviors: function () {
        return {};
      },
  
      currentlyFocusedElement: function (options) {
        if (!!this.ui.searchclear && $(this.ui.searchclear).is(':visible') && options &&
            options.shiftKey) {
          return this.ui.searchclear;
        } else {
          return this.ui.searchbox;
        }
      },
  
      triggers: {
        'click @ui.searchbox': 'click',
        'click @ui.searchicon': 'click'
      },
  
      events: {
        'keyup @ui.searchbox': 'onKeyUp',
        'keydown @ui.searchbox': 'onKeyDown',
        'click @ui.searchclear': 'onClickClear',
        'keydown @ui.searchclear': 'onClickClear'
      },
  
      constructor: function SearchTypeView(options) {
        options || (options = {});
        (options.placeholder !== undefined) || (options.placeholder = lang.placeholderDefault);
        options.clearOnSelect || (options.clearOnSelect = false);
        options.items || (options.items = 'all');
        options.delay || (options.delay = 100);
        options.DictItemView || (options.DictItemView = DictItemView);
        options.disabledMessage || (options.disabledMessage = '');
        options.prettyScrolling || (options.prettyScrolling = false);
        var connector;
        if (options.collection) {
          connector = options.collection.connector;
        } else {
          if (!options.context) {
            throw new Error('Context is missing in the constructor options');
          }
          connector = options.context.getObject(ConnectorFactory);
        }

        var Collection = Backbone.Collection.extend({
          model: ItemModel,
          connector: connector            
        });

        var mL = this._getModelsList( options );
        options.collection = new Collection( mL, {
          comparator:function (item) {
            return item.get('name_formatted').toLowerCase();
          }
        } );
        
        if (!options.model) {
          options.model = new ItemModel(undefined, {connector: connector } );
        }
        
        Marionette.LayoutView.prototype.constructor.call(this, options);
      },
      
      onRender: function () {
        var that = this;
        $(this.ui.searchicon).on("click", _.bind(this.onClickIcon, this));
        $(this.ui.searchbox).on("click", _.bind(this.onClickIcon, this));
        var typeaheadOptions = {
          items: this.options.items,
          delay: this.options.delay,
          collection: this.collection,
          autoSelect: false,
          matcher: this._matchMembers,
          sorter: this._sortMembers,
          source: _.bind(this._retrieveDictData, this),
          displayText: _.bind(this._retrieveDisplayText, this),
          highlighter: _.bind(this._renderHighlighter, this),
          afterSelect: _.bind(this._afterSelect, this),
          nextHighlighter: _.bind(this._nextHighlighter, this),
          accessibility: _.bind(this._accessibility, this),
          currentHighlighter: _.bind(this._currentHighlighter, this),
          prettyScrolling: this.options.prettyScrolling,
          appendTo: this.ui.dictrpicker,
          handleNoResults: true,
          emptyTemplate: emptyTemplate({"noresultsfound": lang.noResults}),
          beforeShow: this._beforePositioning,
          afterShow: _.bind(this._positionContainer, this),
          minLength: 0
        };
        if (this.options.scrollContainerHeight) {
          typeaheadOptions.scrollContainerHeight = this.options.scrollContainerHeight;
        }
        this.ui.searchbox.typeahead(typeaheadOptions);
        if (this.model.get('id')) {
          this.ui.searchbox.val(Base.formatMemberName(this.model));
        }
        this.updateStyles();
      },
  
      onClickIcon: function () {        
        this.ui.searchbox.typeahead('lookup');
        this.ui.searchbox.focus();
      },

      onKeyUp: function (e) {
        this.updateStyles();
        if (this.ui.searchbox.val() === "") {
          this.trigger('item:clear');
          this.ui.searchbox.removeAttr('aria-activedescendant');
        }
      },
  
      onKeyDown: function (e) {
        if (e.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
          if (e.shiftKey) {
            this.updateStyles();
            this.ui.searchbox.typeahead('hide');
          } else {
            e.preventDefault();
            e.stopPropagation();
            this.ui.searchclear.focus();
          }
        }
      },
  
      onClickClear: function (event) {
        if (event.type === "click" || event.keyCode === 13) {
          this.ui.searchbox.val('');
          this.updateStyles();
          this.trigger('item:clear');
          this.ui.searchbox.removeAttr('aria-activedescendant');
          this.ui.searchbox.typeahead('hide');
          this.ui.searchbox.focus();
        } else if (event.keyCode === 9 && $(this.ui.searchclear).is(":visible")) {
          if (event.shiftKey) {
            event.preventDefault();
            event.stopPropagation();
            this.ui.searchbox.focus();
          } else {
            this.updateStyles();
            this.ui.searchbox.typeahead('hide');
          }
        }
      },
  
      updateStyles: function () {
        var clear = this.ui.searchbox.val() && this.ui.searchbox.val().length >= 0;
        
        this.ui.searchclear.css({
          'display': clear ? '' : 'none'
        });
      },
      
      _retrieveDisplayText: function (item) {
          
          // "id" - is KEY field
          return item.get('id');
       },
        
      _retrieveDictData: function (query) {
        
        // Get live-search data by request  
        this.updateStyles();
        return this.collection.models;
      },
  
      _renderHighlighter: function (item) {
        
        // item is value define into _retrieveDisplayText
        // model != this.model
        var model      = this.collection.findWhere({id: item}),
            MemberView = {};
        
        // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
        
        // Here you select the type of display of the item in the drop-down list
        
        MemberView = this.options.DictItemView;
  
        var view = new MemberView({
          model: model,
          connector: this.collection.connector,
          disabledMessage: this.options.disabledMessage
        });
        return view.render().el;
      },
  
      _matchMembers: function (item) {
        return true;
      },
  
      _sortMembers: function (items) {
        return items;
      },
  
      _afterSelect: function (item) {
        var val = this.options.clearOnSelect ? '' : Base.formatMemberName(item);
        this.ui.searchbox.val(val);
        this.updateStyles();
        this.options.DictItemView.pickedValueIsSelected = true;
        // start change trigger
        this.trigger('item:change', {item: item});
      },
      _currentHighlighter: function (item) {
        return;
      },
      _nextHighlighter: function (item) {
        return;
      },
  
      _accessibility: function (item) {
        this.ui.searchbox.attr('aria-activedescendant', item.attr("id"));
        return;
      },
  
      _beforePositioning: function (context) {  //prevent the visiblity of position adjustment
        var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                             '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
        var form = context.$element.closest(scrollSelector);
        if (form.length > 0) {
          if (context.$appendTo) {
            context.$appendTo.addClass('csui-transparent');
          }
        }
      },
  
      _positionContainer: function (context) {
        var placeVertical = '', controlTop = 0, formTop = 0, formHeight = 0;
        var scrollSelector = context.$element.closest('.csui-perfect-scrolling').length > 0 ?
                             '.csui-perfect-scrolling' : '.csui-normal-scrolling'; //.csui-normal-scrolling for touch devices
        var form = context.$element.closest(scrollSelector);
        var contextHeight = context.$scrollContainer.children(
            'ul.typeahead.binf-dropdown-menu').height();
  
        var that = this;
        that.context = context;
        form = form.length > 0 ? form : context.$element.closest('.alpaca-field');
        context.$element.addClass('cs-userfield-height');
        if (form.length > 0) {
          formTop = form.offset().top;
          formHeight = form.height();
          controlTop = context.$element.offset().top;
          if (formTop < 0) {
            formTop = -1 * formTop;
          }
  
          if ((controlTop - formTop) > (formHeight + formTop - controlTop)) {
            if (controlTop > 0 && context.$scrollContainer.height() >
                                  controlTop - form.offset().top) {
              context.$element.css("overflow", "hidden");
              context.$element.perfectScrollbar({suppressScrollX: true});
            }
          }
  
          if (contextHeight < 450) {
            context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').append($("<div" +
                                                                                          " class='picker-spacer'>spacer</div>"));
          }
          context.$scrollContainer.css("height", "auto");
          setTimeout(function () {
            context.$scrollContainer.scrollTop(0);
            context.$scrollContainer.children('ul.typeahead.binf-dropdown-menu').find(
                ".picker-spacer").remove();
  
            var inputEle = context.$element;
            Base.adjustDropDownField(inputEle, context.$scrollContainer, true, that,
                that.hidedictrpicker, context.$scrollContainer);
  
            context.$scrollContainer.perfectScrollbar("update");
            if (context.$appendTo) {
              context.$appendTo.removeClass('csui-transparent');
            }
            that.trigger("dictrpicker:open");
            that.ui.searchbox.attr("aria-expanded", true);
            that.ui.searchbox.attr('aria-owns', 'user-picker-ul');
          }, 0);
        }
      },
  
      hidedictrpicker: function (view) {
        view.context.$scrollContainer.hide();
        view.trigger("dictrpicker:close");
        view.ui.searchbox.attr("aria-expanded", false);
      },

      _getModelsList: function( options ) {
        var i = 0;
        var modelList = [
          new ItemModel({
            id: 0 + '_' + '00',
            viewType        : 'nickName',
            name_formatted  : "#"
          } ) ,
          new ItemModel({
            id: 0 + '_' + '01',
            viewType        : 'docName',
            name_formatted  : "Document name"
          } )
        ];        
        for( i = 0; i < options.attrsForSearch.length; i++ ) {
          var attrOps = options.attrsForSearch[ i ];
          if( attrOps.showinsearch ){
            var mM = new ItemModel({
              id: attrOps.category + '_' + attrOps.attribute,
              viewType        : 'attribute',
              attrType        : attrOps.type,
              categoryID      : attrOps.category,
              attributeID     : attrOps.attribute,
              dictionaryID    : attrOps.DictionaryID,
              defaultsValue   : attrOps.defaults,
              isDictionary    : attrOps.isDictionaty,
              name_formatted  : attrOps.name
            } );           
            modelList.push( mM );
          }            
        }
        return modelList;
      }
    });
  
    return SearchTypeView;
  
  });
  

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/TextFieldView/impl/textFieldView',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<div class=\"csui-control-dictrpicker\">\r\n    <input class=\"binf-form-control search-doc-or-nik\" placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholderName || (depth0 != null ? depth0.placeholderName : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholderName","hash":{}}) : helper)))
    + "\" type=\"text\" value=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\"\r\n        title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit_name_tooltip || (depth0 != null ? depth0.edit_name_tooltip : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit_name_tooltip","hash":{}}) : helper)))
    + "\"> \r\n    <div class=\"cs-search-clear csui-icon formfield_clear click-clear-doc-or-nik\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\"\r\n        aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\" style=\"\" tabindex=\"0\"></div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_TextFieldView_impl_textFieldView', t);
return t;
});
/* END_TEMPLATE */
;
csui.define('pawdattributes/dialogs/searchlinkeddocuments/TextFieldView/textFieldView.view',[
    "csui/lib/underscore",
    "csui/lib/jquery",
    "csui/lib/marionette",
    "csui/lib/backbone",
    "csui/utils/base",
    "csui/utils/contexts/factories/connector",
    "pawdattributes/models/searchTypeItem",
    "csui/behaviors/keyboard.navigation/tabable.region.behavior",
    "pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem.view",  // View item drop-down list    
    "i18n!pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/searchTypePicker.lang",
    "hbs!pawdattributes/dialogs/searchlinkeddocuments/TextFieldView/impl/textFieldView",
    "css!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker",
    "csui/lib/bootstrap3-typeahead",
    "csui/lib/jquery.when.all"
  ], function (   _, $, 
                  Marionette, 
                  Backbone,
                  Base,
                  ConnectorFactory,
                  ItemModel,
                  TabableRegionBehavior, 
                  DictItemView,
                  lang, 
                  template
              ) {
  
    var SearchTypeView = Marionette.LayoutView.extend({
  
      template: template,
      templateHelpers : function () {
        return { 
            placeholderName:this.options.templateData.placeholder
        };
      },

      ui: {
        searchbox: "input.search-doc-or-nik",
        searchclear: "div.click-clear-doc-or-nik"
      },
      
      events: {
        "click @ui.searchclear": "onClickClear",
        "keydown @ui.searchclear": "onClickClear",
        "keyup @ui.searchbox": "onKeyPress"
      },

      constructor: function SearchTypeView(options) {
        options || (options = {});
        this.options = options;
        Marionette.LayoutView.prototype.constructor.call(this, options);
      },
      
      onRender: function () {
        var that = this;
      },

      onClickClear: function( e ){
        if (e.type === "click" || e.keyCode === 13) {
            this.ui.searchbox.val('');
            this.ui.searchbox.focus();
          } else { 
                if (e.keyCode === 9 /*Tab*/ && $(this.ui.searchclear).is(":visible") ) {
                    if (e.shiftKey) {
                        e.preventDefault();
                        e.stopPropagation();
                        this.ui.searchbox.focus();
                    }
                }
            }
      },

      onKeyPress :function() {
        var self = this;
        setTimeout( function() {
          self.trigger( 'field:changed', { fieldvalue: self.getValue(), fieldView: self } );
        }, 100 );
        return true;
      },

      getValue: function(){
        return this.ui.searchbox.val();
      }
    });
  
    return SearchTypeView;
  
  });
  

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/IntegerFieldView/impl/integerFieldView',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<div class=\"csui-control-dictrpicker\">\r\n    <input class=\"binf-form-control search-doc-or-nik\" placeholder=\""
    + this.escapeExpression(((helper = (helper = helpers.placeholderName || (depth0 != null ? depth0.placeholderName : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"placeholderName","hash":{}}) : helper)))
    + "\" type=\"number\" value=\""
    + this.escapeExpression(((helper = (helper = helpers.name || (depth0 != null ? depth0.name : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"name","hash":{}}) : helper)))
    + "\"\r\n        title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit_name_tooltip || (depth0 != null ? depth0.edit_name_tooltip : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit_name_tooltip","hash":{}}) : helper)))
    + "\"> \r\n    <div class=\"cs-search-clear csui-icon formfield_clear click-clear-doc-or-nik\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\"\r\n        aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.clearValue || (depth0 != null ? depth0.clearValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"clearValue","hash":{}}) : helper)))
    + "\" style=\"\" tabindex=\"0\"></div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_IntegerFieldView_impl_integerFieldView', t);
return t;
});
/* END_TEMPLATE */
;
csui.define('pawdattributes/dialogs/searchlinkeddocuments/IntegerFieldView/integerFieldView.view',[
    "csui/lib/underscore",
    "csui/lib/jquery",
    "csui/lib/marionette",
    "csui/lib/backbone",
    "csui/utils/base",
    "csui/utils/contexts/factories/connector",
    "pawdattributes/models/searchTypeItem",
    "csui/behaviors/keyboard.navigation/tabable.region.behavior",
    "pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypeItem.view",  // View item drop-down list    
    "i18n!pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/searchTypePicker.lang",
    "hbs!pawdattributes/dialogs/searchlinkeddocuments/IntegerFieldView/impl/integerFieldView",
    "css!pawdattributes/dialogs/searchlinkeddocuments/searchtype/impl/searchTypePicker",
    "csui/lib/bootstrap3-typeahead",
    "csui/lib/jquery.when.all"
  ], function (   _, $, 
                  Marionette, 
                  Backbone,
                  Base,
                  ConnectorFactory,
                  ItemModel,
                  TabableRegionBehavior, 
                  DictItemView,
                  lang, 
                  template
              ) {
  
    var SearchTypeView = Marionette.LayoutView.extend({
  
      template: template,
      templateHelpers : function () {
        return { 
            placeholderName:this.options.templateData.placeholder
        };
      },

      ui: {
        searchbox: "input.search-doc-or-nik",
        searchclear: "div.click-clear-doc-or-nik"
      },
      
      events: {
        "click @ui.searchclear": "onClickClear",
        "keydown @ui.searchclear": "onClickClear",
        "keyup @ui.searchbox": "onKeyPress"
      },

      constructor: function SearchTypeView(options) {
        options || (options = {});
        this.options = options;
        Marionette.LayoutView.prototype.constructor.call(this, options);
      },
      
      onRender: function () {
        var that = this;
      },

      onClickClear: function( e ){
        if (e.type === "click" || e.keyCode === 13) {
            this.ui.searchbox.val('');
            this.ui.searchbox.focus();
          } else { 
                if (e.keyCode === 9 /*Tab*/ && $(this.ui.searchclear).is(":visible") ) {
                    if (e.shiftKey) {
                        e.preventDefault();
                        e.stopPropagation();
                        this.ui.searchbox.focus();
                    }
                }
            }
      },

      onKeyPress :function() {
        var self = this;
        setTimeout( function() {
          self.trigger( 'field:changed', { fieldvalue: self.getValue(), fieldView: self } );
        }, 100 );
        return true;
      },

      getValue: function(){
        return this.ui.searchbox.val();
      }
    });
  
    return SearchTypeView;
  
  });
  

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/searchList',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    return "<div class=\"tile-content\" role=\"listbox\">\r\n  <div class=\"binf-list-group\"></div>\r\n  <div class=\"binf-sr-only\" aria-live=\"off\"></div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_SearchListView_impl_searchList', t);
return t;
});
/* END_TEMPLATE */
;

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/empty',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "<div class=\"conws-team emptyview cs-emptylist-text\">\r\n    <span>"
    + this.escapeExpression(((helper = (helper = helpers.noResultsPlaceholder || (depth0 != null ? depth0.noResultsPlaceholder : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noResultsPlaceholder","hash":{}}) : helper)))
    + "</span>\r\n</div>\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_SearchListView_impl_empty', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/searchList',[],function(){});
csui.define('pawdattributes/dialogs/searchlinkeddocuments/SearchListView/searchList.view',[
    "require",
    "module", 
    "csui/lib/jquery", 
    "csui/lib/underscore", 
    "csui/lib/marionette",
    "csui/lib/backbone",
    "csui/controls/list/list.view",
    "csui/controls/listitem/listitemstandard.view",
    "hbs!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/searchList",
    'hbs!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/empty',
    "css!pawdattributes/dialogs/searchlinkeddocuments/SearchListView/impl/searchList"
  ], function (   
          require,
          module, 
          $, 
          _, 
          Marionette, 
          Backbone,
          ListView,
          StandardListItem,
          template,
          EmptyTemplate ) {
    var EmptyView = Marionette.ItemView.extend({

        constructor: function TeamEmptyView(options) {
            Marionette.ItemView.prototype.constructor.apply(this, arguments);
        },
    
        template: EmptyTemplate
    });

    var SearchResultView = ListView.extend({
        constructor: function SearchResultView(options) {
            options || (options = {});
            if( options.collection ) {
                this.collection = options.collection;
            }
            ListView.prototype.constructor.apply(this, arguments);
        },
        
        initialize: function (options) {
            options || (options = {});
        },
        childEvents: {
            'click:item': 'onClickItem'
        },
        template: template,
        templateHelpers: function () {
            return {
            };  
        },
        
        childView: StandardListItem,
        
        getEmptyView: function () {
            return EmptyView;
        },

        emptyViewOptions: {
            templateHelpers: function () {
                return {
                    noResultsPlaceholder: "Nothing found (("
                };
            }
        },
        childViewOptions: {
            templateHelpers: function () {
                return {
                    name: this.model.get('Name'),
                    icon: null
                };
            }
        },
        onClickItem: function (target) {
            this.trigger('document:selected', target.model.attributes );
            return;
        }
          
    } );

    return SearchResultView;
});

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    return "<div id=\"kpo-search-container\" class=\"kpo-search-container\">\r\n  <div class=\"kpo-search-type\">\r\n  </div>\r\n  <div id=\"kpo-search-filter\" class=\"kpo-search-filter\">\r\n  </div>\r\n  <div id=\"kpo-search-result\" class=\"kpo-search-result\">\r\n  </div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_searchlinkeddocuments_search.linked.documents', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents.view',[
  "require",
  "csui/lib/jquery", 
  "csui/lib/underscore", 
  "csui/lib/marionette",
  "csui/lib/backbone",
  'csui/utils/url',
  'csui/utils/base',
  "pawdattributes/dialogs/searchlinkeddocuments/searchtype/searchtype.view",
  "pawdattributes/dialogs/searchlinkeddocuments/TextFieldView/textFieldView.view",
  "pawdattributes/dialogs/searchlinkeddocuments/IntegerFieldView/integerFieldView.view",
  "pawdattributes/dialogs/searchlinkeddocuments/SearchListView/searchList.view",
  "pawdattributes/form/fields/datetimefield/pawddatetimefield.view",
  "pawdattributes/form/fields/usergroupfield/pawdusergroupfield.view",
  "pawdattributes/form/fields/pawdbooleanfield/pawdbooleanfield.view",

  "csui/controls/globalmessage/globalmessage",
  
  "hbs!pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents",
  "i18n!pawdattributes/dialogs/searchlinkeddocuments/searchtype/nls/searchTypePicker.lang",
  "csui/controls/mixins/layoutview.events.propagation/layoutview.events.propagation.mixin"
], function (   
        require,
        $, 
        _, 
        Marionette, 
        Backbone,  
        Url, 
        base,     
        SearchTypeView,
        TextFieldView,
        IntegerFieldView,
        SearchListView,
        DateView,
        UserGroupView,
        BooleanFieldView,
        GlobalMessage,
        template, 
        lang,
        LayoutViewEventsPropagationMixin ) {

  var SearchLinkedDocumentsView = Marionette.LayoutView.extend({

    template: template,

    regions: {
      searchTypeRegion: '#kpo-search-container > div.kpo-search-type',
      searchFilterRegion: '#kpo-search-container > div.kpo-search-filter',
      searchResultRegion: '#kpo-search-container > div.kpo-search-result',
    },

    ui: {
      searchFilterBox: "#kpo-search-filter",
      searchResultBox: "#kpo-search-result"
    },

    events: {
      'resize @ui.searchFilterBox': 'onResizeSearchFilter'
    },

    constructor: function SearchLinkedDocumentsView(options) {
      options || (options = {});
      
      Marionette.LayoutView.prototype.constructor.call(this, options);

      this.propagateEventsToRegions();

      this.originatingView = this.options.alpacaField.connector.config.formView.options.originatingView;
      this.ajaxConnector = this.options.alpacaField.connector.config.formView.node.connector;

      this.attrsForDisplayed      = options.attrsForDisplayed;
      this.attrsForSearch         = options.attrsForSearch;
      this.makeCrossLink          = (options.makeCrossLink)?1:0;
      this.parentClassifications  = (options.parentClassifications)?options.parentClassifications:-1;
      this.withVersions           = (options.withVersions)?1:0;
      this.alpacaField            = options.alpacaField;
      this.node                   = options.node;
      this.setSearchTypeView( options );
      this.setSearchResultView( null );

      this.listenTo(this, 'searchButton:click', this.onStartSearch);
      
      $(window).bind("resize.app", this.onWinRefresh);
    },

    className: "kpo-modal-search-linked",
    
    onDestroy: function () {
      clearInterval(this.filterRisizeInterval);
      $(window).unbind("resize.app", this.onWinRefresh);
    },

    onRender: function () {

      if( this.searchTypeView ){
        this.searchTypeRegion.show( this.searchTypeView );
        this.listenTo(this.searchTypeView, 'item:change', this.onSearchTypeChange);
        this.listenTo(this.searchTypeView, 'item:clear', this.onClearFiltersRegion);
      }
      if( this.searchListView ){
        this.searchResultRegion.show( this.searchListView );
      }

      this.filterHeight = this.ui.searchFilterBox.height();
      var self = this;
      this.filterRisizeInterval = setInterval( function() { self.checkFilterResize() }, 50);
      this.listenTo(this.searchTypeView, 'item:clear', this.onClearFiltersRegion);
      this.listenTo(this, 'filterContainer:resized', this.onResizeSearchFilter);
    },
    getV2UrlPrefix: function() {
        var updatedData = Url.combine( this.ajaxConnector.connection.url.replace("/api/v1", "/api/v2"));
        return updatedData;
    },
    checkFilterResize: function(){
      if(  this.filterHeight !== this.ui.searchFilterBox.height() ) {
        this.trigger( "filterContainer:resized", this.ui.searchFilterBox, this.ui.searchFilterBox.height() );
      }
      this.filterHeight = this.ui.searchFilterBox.height();
    },

    onResizeSearchFilter: function ( el, newHeight ) {
      this.ui.searchResultBox.css("height","calc(100% - " + ( newHeight + 40 ) + "px)");
    },

    onClearFiltersRegion: function( args ){
      this.searchFilterRegion.empty();
      this.trigger( "searchState:changed", false );
    },

    onSearchTypeChange: function( args ){
      //clear search results
      this.setSearchResultView( null );
      this.searchResultRegion.show( this.searchListView );

      this.editValue = args.item.attributes;
      var _Options, _Schema;
      this.currentSearchType = this.editValue.viewType;
      this.attrType = null;
      switch( this.currentSearchType ){

        case  "docName":
          this.searchFilterRegion.empty();
          this.setTextFieldView( {
            //context:this.options.context,
            templateData:{
              placeholder: lang.placeholderEnterDocumentName
            }
          } );
          if( this.textFieldView ){
            this.searchFilterRegion.show( this.textFieldView );
          }
        break;
        case  "nickName":
          this.searchFilterRegion.empty();
          this.setTextFieldView( {
            //context:this.options.context,
            templateData:{
              placeholder: lang.placeholderEnterNikName
            }
          } );
          if( this.textFieldView ){
            this.searchFilterRegion.show( this.textFieldView );
          }
        break;
        case  "attribute":
          this.searchFilterRegion.empty();
          this.attrType  = this.editValue.attrType;
          this.attrId = this.editValue.attributeID;
          this.catId = this.editValue.categoryID;
          this.dictId = this.editValue.dictionaryID;
          this.defaultsValues = this.editValue.defaultsValue;
          switch( this.attrType ) {
            /* string types */
            case  this.checkType( this.attrType, 650, -1, 10, 11, 651, 616, 690, 691, 652, 680 ):
            /*  pawd string, 
                string, 
                string popup, 
                string multiline, 
                pawd string multiline, 
                pawd string popup,
                pawd string doc number,
                pawd system name
                pawd classification path
                pawd sap select */
                this.searchFilterRegion.empty();
                this.setTextFieldView( {
                  //context:this.options.context,
                  templateData:{
                    placeholder: lang.placeholderEnterValue
                  }
                } );
                if( this.textFieldView ){
                  this.searchFilterRegion.show( this.textFieldView );
                }
            break;
            /* integer types */
            case  this.checkType( this.attrType, 640, 2, 12, 641 ):
            /*  pawd integer, 
                integer, 
                integer popup, 
                pawd doc link */
                this.searchFilterRegion.empty();
                this.setIntegerFieldView( {
                  //context:this.options.context,
                  templateData:{
                    placeholder: lang.placeholderEnterValue
                  }
                } );
                if( this.integerFieldView ){
                  this.searchFilterRegion.show( this.integerFieldView );
                }
            break;
            /* date types */
            case  this.checkType( this.attrType, 630, -7, 13 ):
            /*  pawd date, 
                date, 
                date popup */
                this.searchFilterRegion.empty();
                _Options={
                  dateFormat: "MM/DD/YYYY HH:mm:ss",
                  disabled: false,
                  disallowEmptySpaces: false,
                  hidden: false,
                  hideInitValidationError: true,
                  label: "PAWD Date",
                  labelModifed: true,
                  mode: "update",
                  readonly: false,
                  setRequiredFieldsEditable: false,
                  showMessages: true,
                  type: "pawddatetime",
                  validate: true,
                  picker:{
                    extraFormats: ["MM/DD/YYYY hh:mm:ss a", "MM/DD/YYYY HH:mm", "MM/DD/YYYY"],
                    format: "MM/DD/YYYY HH:mm:ss",
                    useCurrent: false,
                  }
                };
                _Schema = {
                  include_time: true,
                  isAvailableAttribute: true,
                  isVisibleAttribute: true,
                  readonly: false,
                  required: false,
                  title: "PAWD Date",
                  type: "string"
                };
                this.setDateView( 
                  { model: new Backbone.Model({
                      data: null,
                      options: _Options,
                      schema: _Schema,
                      inputType: 'text',
                      id: this.alpacaField.id
            
                    }),
                    id: _.uniqueId(this.alpacaField.id), // wrapper <div>
                    labelId: null,
                    descriptionId: null,
                    value: {},
                    readonly: true,
                    dataId: this.name,
                    path: null,
                    alpaca: {
                      data: {},
                      options: _Options,
                      schema: _Schema
                    }
                  }
                );
                if( this.dateTypeView ){
                  this.searchFilterRegion.show( this.dateTypeView );
                }
            break;
            /* doc link types */
            case  this.checkType( this.attrType, 641 ):
            /* pawd doc link */

            break;
            /* user group types */
            case  this.checkType( this.attrType, 14, 19, 615, 614 ):
            /* user,
               user popup,
               pawd user,
               pawd user of group */
               
               this.searchFilterRegion.empty();
                _Options={
                  allowOptionalEmpty: true,
                  attributes: {},
                  autocomplete: false,
                  data: {},
                  disabled: false,
                  disallowEmptySpaces: false,
                  hidden: false,
                  hideInitValidationError: true,
                  label: " PAWD ( User )",
                  labelModifed: true,
                  mode: "update",
                  readonly: false,
                  setRequiredFieldsEditable: false,
                  showMessages: true,
                  type: "pawdusergroup",
                  validate: true
                };
                _Schema = {
                  SelectGroup: true,
                  isAvailableAttribute: true,
                  isVisibleAttribute: true,
                  readonly: false,
                  required: true,
                  title: " PAWD ( User )",
                  type: "integer",
                };
                this.setUserGroupView( 
                  {
                    context: this.options.context,
                    data: {},
                    applyFlag: false,
                    model: new Backbone.Model({
                      data:  {},
                      options: _Options,
                      schema: _Schema,
                      id: _.uniqueId(this.alpacaField.id)
                    }),
                    dataId: null,
                    alpacaField: this.alpacaField,
                    labelId: null,
                    descriptionId: null,
                    path: this.path,
                    alpaca: {
                      data:  {},
                      options: _Options,
                      schema: _Schema
                    },
                    id: _.uniqueId(this.id), // wrapper <div>
                  }
                );
                if( this.userGroupView ){
                  this.searchFilterRegion.show( this.userGroupView );
                }
            break;
            /* boolean types */
            case  this.checkType( this.attrType, 670, 5 ):
            /* pawd boolean,
               boolean */            
            this.searchFilterRegion.empty();
            _Options={
              disabled: false,
              hidden: false,
              hideInitValidationError: true,
              label: "",
              labelModifed: true,
              mode: "update",
              readonly: false,
              rightLabel: "",
              setRequiredFieldsEditable: false,
              showMessages: true,
              type: "pawdcheckbox",
              validate: true,
            };
            _Schema = {
              isAvailableAttribute: true,
              isVisibleAttribute: true,
              readonly: false,
              required: false,
              title: "",
              type: "boolean"
            };
            this.setBooleanFieldView( 
              {
                model: new Backbone.Model({
                  data: null,
                  options: _Options,
                  schema: _Schema,
                  id: _.uniqueId(this.alpacaField.id) // <input type="checkbox"
                }),
                id: _.uniqueId(this.alpacaField.id), // wrapper <div>
                alpacaField: this.alpacaField,
                labelId: null,
                descriptionId: null,
                value: null,
                readonly: true,
                dataId: null,
                path: null,
                alpaca: {
                  data: null,
                  options: _Options,
                  schema: _Schema
                }
              }
            );
            if( this.booleanFieldView ){
              this.searchFilterRegion.show( this.booleanFieldView );
            }
            break;

            /* dictionary types */
            case  this.checkType( this.attrType, 600 ):
            /* pawd dictionary */
              this.searchFilterRegion.empty();
              var _schema = {
                  AnotherAttrNum: null,
                  CurrentPrimaryKey: "",
                  DictionaryID: args.item.get('dictionaryID'),
                  DictionaryTableName: "",
                  TableFieldName: "",
                  isAvailableAttribute: true,
                  isVisibleAttribute: true,
                  readonly: false,
                  required: true,
                  title: "",
                  type: "kpodictionary"
              };
              this.setDictionaryFieldView( {
                context:this.options.context,
                data: {
                  // defauld row values
                },
                applyFlag: false,
                model: new Backbone.Model({
                    data: {/* defauld row values */ },
                    options: {},
                    schema: _schema,
                    //id: this.id
                  }),
                  alpacaField: this.alpacaField,
                  labelId: null,
                  descriptionId: null,
                  path: null,
                  alpaca: {
                    data: {/* defauld row values */ },
                    options: {},
                    schema: _schema
                  },
                  id: _.uniqueId(this.id) // wrapper <div>
                } );
              this.listenToOnce(this, 'dictionaryFildIsCreated', this.showDictionaryField);
              
            break;

            /* multi dictionary types */
            case  this.checkType( this.attrType, 620 ):
            /* pawd multi dictionary */

            break;
          }
        break;
      }
    },

    checkType: function(){
      var i, ret = -100000;
      for( i = 1; i<arguments.length; i++ ) {
        if( arguments[0] == arguments[i] ){
          ret = arguments[0];
          break;
        }
      }
      return ret;
    },
    showDictionaryField: function ( e ) {
      if( this.dictionaryFieldView ){        
        this.searchFilterRegion.show( this.dictionaryFieldView );
      }
    },

    onDomRefresh: function () {
      
    },

    onShow: function () {
      _.each(this.regionManager.regions, function (region) {
        if (region.currentView) {
          region.currentView.trigger('show');
        }
      });
    },

    close: function () {
      this.destroy();
      this.trigger('close');
    },

    setSearchTypeView: function( options ) {
    this.searchTypeView = new SearchTypeView({
        // options - parameters
        context: options.context,
        attrsForDisplayed: options.attrsForDisplayed,
        attrsForSearch: options.attrsForSearch,
        makeCrossLink: options.makeCrossLink,
        parentClassifications: options.parentClassifications,
        withVersions: options.withVersions
      });        
      return true;
    },
    setBooleanFieldView: function( options ){
      this.booleanFieldView = new BooleanFieldView( options );
      this.currentFilterView = this.booleanFieldView;
      this.listenTo(this.booleanFieldView, 'field:changed', this.onFilterValueChange);
      this.booleanFieldView.trigger( 'field:changed', { fieldvalue: false, fieldView: this.booleanFieldView } );
      return true;
    },
    setUserGroupView: function( options ){
      this.userGroupView = new UserGroupView( options );
      this.currentFilterView = this.userGroupView;
      this.listenTo(this.userGroupView, 'field:changed', this.onFilterValueChange);
      return true;
    },
    setDateView: function( options ) {
      this.dateTypeView = new DateView( options );
      this.currentFilterView = this.dateTypeView;
      this.listenTo(this.dateTypeView, 'field:changed', this.onFilterValueChange);
      return true;
    },

    setDictionaryFieldView: function( options ) {
      var self = this;
      // It's a regular GET request.
      // It is async.
      // Therefore, the next action only after its completion.
      csui.require(  ["kpodictionaries/form/fields/kpodictionaryfield/kpodictionaryfield.view"], 
                _.bind( function( DictionaryFieldView ) {
                  self.dictionaryFieldView = new DictionaryFieldView( options );
                  self.trigger('dictionaryFildIsCreated', self );
                  self.listenTo(this.dictionaryFieldView, 'field:changed', self.onFilterValueChange);
                  self.currentFilterView = self.dictionaryFieldView;
                }, this )
              );
    },

    setTextFieldView: function( options ) {
      this.textFieldView = new TextFieldView( options );
      this.currentFilterView = this.textFieldView;
      this.listenTo(this.textFieldView, 'field:changed', this.onFilterValueChange);
      return true;
    },

    setIntegerFieldView: function( options ) {
      this.IntegerFieldView = new IntegerFieldView( options );
      this.currentFilterView = this.IntegerFieldView;
      this.listenTo(this.IntegerFieldView, 'field:changed', this.onFilterValueChange);
      return true;
    },

    onFilterValueChange: function( e ) {
      if( e.fieldView instanceof BooleanFieldView ){
        this.trigger( "searchState:changed", true );
      } else {
        if( e.fieldvalue ){
          this.trigger( "searchState:changed", true );
        } else {
          this.trigger( "searchState:changed", false );
        }
      }
    },

    onStartSearch:function(){
      /*
      this.currentSearchType
      this.currentFilterView

      this.attrType
      this.attrId
      this.catId
      this.dictId
      this.defaultsValues
      */
     var filterValue = this.currentFilterView.getValue();

      /*
     var ItemModel = Backbone.Model.extend({
      defaults: {
          name: "Not specified"
        }
      });
      var Collection = Backbone.Collection.extend({
          model: ItemModel//,
          //connector: connector            
        });
      var i, modelList=[];
      for( i = 0; i <50; i++ ) {
          
        var mM = new ItemModel({
          name: 'text_'+ i
        });
        modelList.push( mM );
      }
      var collection = new Collection( modelList );
      //this.searchListView = new SearchListView({collection:collection});  
      this.setSearchResultView( {collection:collection} );
      this.searchResultRegion.show( this.searchListView );
      */

      var documentname_value, nickname_value, data = [];
      switch( this.currentSearchType ) {
        case  "docName":
          documentname_value = filterValue;
        break;
        case  "nickName":
          nickname_value = filterValue;
        break;
        case  "attribute":
          this.attrType  = this.editValue.attrType;
          this.attrId = this.editValue.attributeID;
          this.catId = this.editValue.categoryID;
          this.dictId = this.editValue.dictionaryID;
          this.defaultsValues = this.editValue.defaultsValue;
          
          var defaultsValues = [];
          if( this.defaultsValues && this.defaultsValues.length > 0 ){
            var i = 0;
            for( i = 0; i<this.defaultsValues.length; i++ ){
              defaultsValues.push[ this.defaultsValues[i].value ];
            }
          }
          data=[{	
              attribute: this.attrId,
              category: this.catId,
              defvalues: defaultsValues,
              orand: null,
              requiredfield: 0,
              showinsearch: 1,
              type: this.attrType,
              value: ( typeof filterValue === 'object' )?filterValue.id:filterValue
          }];
        break;
      }


      this._blockActions();
      return this.ajaxConnector
      .makeAjaxCall({
        type: 'POST',
        url: Url.combine(this.getV2UrlPrefix(), 'pawdattributes', 'GetSearchLinkedObjects'),
        data: {
            'objID':this.node.id,
            'parentID':0,
            'nickname':nickname_value,
            'documentname':documentname_value,
            'parentClassifications':this.parentClassifications,
            'withVersions':this.withVersions,
            'data': JSON.stringify( data )
        }
      })
      .done(_.bind(function (response) {
        
        var result = response.results.data;
        var i = 0, nodeItem, modelList=[];

        var ItemModel = Backbone.Model.extend({
          defaults: {
              Name: "Not specified",
              DataID: null,
              SubType:null,
              OwnerID:null
            }
        });
        var Collection = Backbone.Collection.extend({
            model: ItemModel           
        });
        for( i = 0; i<result.length; i++ ){
          nodeItem = result[i];
          var mM = new ItemModel( nodeItem );
          modelList.push( mM );
        }
        var collection = new Collection( modelList );
        this.setSearchResultView( {collection:collection} );
        this.searchResultRegion.show( this.searchListView );
      }, this))
      .fail(_.bind(function (jqxhr) {
        
        var error = new base.Error(jqxhr);
        GlobalMessage.showMessage('error', error.message);
        this.trigger('forms:error');
      }, this))
      .always(_.bind(function () {
        this._unblockActions();
        
      }, this));
    },
    setSearchResultView: function( options ){
      if( this.searchListView ){
        this.searchListView.destroy();
      }
      this.searchListView = new SearchListView( options );  
      this.listenTo( this.searchListView, 'document:selected', this.onDocumentSelected );      
    },
    _blockActions: function () {
        
        this.originatingView && this.originatingView.blockActions && this.originatingView.blockActions();
    },

    _unblockActions: function () {
        this.originatingView && this.originatingView.unblockActions && this.originatingView.unblockActions();
    },
    onDocumentSelected: function( args ){
      this.trigger( 'document:selected', args );
    }
  });

  _.extend(SearchLinkedDocumentsView.prototype, LayoutViewEventsPropagationMixin);

  return SearchLinkedDocumentsView;

});


csui.define('css!pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents',[],function(){});
csui.define('pawdattributes/form/impl/fields/documentlinkinteger/documentlinkinteger.editable.behavior',[
    'require',
    'csui/lib/underscore', 
    'csui/lib/jquery', 
    'csui/lib/marionette', 
    'csui/utils/base',
    'csui/utils/url',
    'csui/controls/globalmessage/globalmessage',
    'pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents.view',
    'css!pawdattributes/dialogs/searchlinkeddocuments/search.linked.documents'
], function ( require,
              _, 
              $,
              Marionette, 
              base,
              Url,
              GlobalMessage,
              SearchLinkedDocumentsView
            ) {

  var DocLinkIntEditableBehavior = Marionette.Behavior.extend({

    constructor: function DocLinkIntEditableBehavior(options, view) {
      Marionette.Behavior.prototype.constructor.apply(this, arguments);
      this.view = view;
      this.view.formView = this.view.options.alpacaField && 
                           this.view.options.alpacaField.connector.config.formView;
      this.ajaxConnector =  this.view.options.alpacaField.connector.config.formView.node.connector;
      this.originatingView = this.view.options.alpacaField.connector.config.formView.options.originatingView;
      this.view.getEditableBehavior = _.bind(function () {
        return this;
      }, this);
      this.SearchDocumentsDialog = null;
    },

    ui: function () {

      return _.extend({
        editIcon: '.csui-icon-edit.icon-edit',
        cancelIcon: '.edit-cancel',
        icons: '.inline-edit-icon',

        readArea: '.cs-field-read',
        readAreaInner: '.cs-field-read-inner',
        writeArea: '.cs-field-write',
        applyAll: '.apply-all'

      }, this.view.ui );
    },

    events: {
      'click @ui.editIcon': 'onEditIconClicked',
      'paste': 'onKeyPress',
      'keypress': 'onKeyPress',
      'keydown': 'onKeyDown',
      'mousedown': 'onMouseDown',
      'touchend': 'onMouseDown'
    },

    onRender: function () {

    },

    disableField: function () {

    },

    onDestroy: function () {

    },

    showSearchDialog: function() {
        var self = this;
        csui.require(['csui/controls/dialog/dialog.view'], function(){
            self.dialogButtons = [{
              id: 'search',
              label:'Search',
              'default': true,
              disabled: true,
              click: _.bind(self.onSearchButton, self)
            },{
              id: 'clear',
              label:'Clear',
              disabled: false,
              click: _.bind(self.onClearButton, self)
            },{
              label: 'Cancel',
              close: true
            }];    
            self.SearchDocumentsDialog = arguments[0];
            self.SearchDocumentsDialogBodyView = new SearchLinkedDocumentsView( {
                
              // options parameters
              context               : self.options.context,
              alpacaField           : self.options.alpacaField,
              attrsForDisplayed     : self.options.attrsForDisplayed,
              attrsForSearch        : self.options.attrsForSearch,
              makeCrossLink         : self.options.makeCrossLink,
              parentClassifications : self.options.parentClassifications,
              withVersions          : self.options.withVersions,
              node                  : self.options.node
            });

            self.SearchDocumentsDialog = new self.SearchDocumentsDialog({
              title: 'Search documents',//options.dialogTitle,
              headerView: null,//this._headerControl,
              view: self.SearchDocumentsDialogBodyView,
              className: 'kpo-search-linked-documents',//alpaca-control binf-col-sm-9
              attributes: {
                //'aria-label': 'xxxxxxxx',//options.dialogTitle
              },
              largeSize: false,
              buttons: self.dialogButtons
            });
            self.listenTo( self.SearchDocumentsDialogBodyView, 'document:selected', self.onDocumentSelected );
            self.listenTo( self.SearchDocumentsDialogBodyView, 'searchState:changed', self.onSearchStateChange);
            self.SearchDocumentsDialog.show();
        } );
    },
    
    onDocumentSelected: function ( args ) {
      // set form value
      this.view.options.alpacaField.setValueAndValidate( args.DataID );
      // save form data
      this.view.options.alpacaField.fieldView.setValue( args.DataID );
      // refresh view
      var viewFieldID = this.view.options.alpacaField.id + '_link';
      this.field = $('#' + viewFieldID );
      this._blockActions();
      return this.ajaxConnector
      .makeAjaxCall({
        type: 'GET',
        url: Url.combine(this.getV2UrlPrefix(), 'kponodes', 'GetNodeName') + "?id=" + args.DataID
      })
      .done(_.bind(function (response) {
        if( response.results.ok ) {
          this.field.html("<a href='" + response.results.data.link + "'>" + response.results.data.name + "</a>");
        } else {
          throw new Error( response.results.errMsg );
        }
      }, this))
      .fail(_.bind(function (jqxhr) {
        var error = new base.Error(jqxhr);
        GlobalMessage.showMessage('error', error.message);
        this.trigger('forms:error');
      }, this))
      .always(_.bind(function () {
        this._unblockActions();
        this.SearchDocumentsDialog.stopListening();
        this.SearchDocumentsDialog.destroy();  
      }, this));      
    },

    onSearchStateChange: function (e) {
      var searchButton = this.SearchDocumentsDialog.footerView.getButtons()[0];
      searchButton.model.set("disabled", !e);
      searchButton.$el.prop("disabled", !e);
    },
    onEditIconClicked: function (e) {
        e.stopImmediatePropagation();
        // Show search dialog
        this.showSearchDialog();        
    },
    onSearchButton: function (e) {
      this.SearchDocumentsDialogBodyView.trigger("searchButton:click");
    },
    onClearButton: function (e) {
      // set form value
      this.view.options.alpacaField.setValueAndValidate( null );
      // save form data
      this.view.options.alpacaField.fieldView.setValue( null );
      // refresh view
      var viewFieldID = this.view.options.alpacaField.id + '_link';
      this.field = $('#' + viewFieldID );      
      this.field.html("Add value");
      this.SearchDocumentsDialog.stopListening();
      this.SearchDocumentsDialog.destroy(); 
    },
    _blockActions: function () {
        
      this.originatingView && this.originatingView.blockActions && this.originatingView.blockActions();
    },
    _unblockActions: function () {
        this.originatingView && this.originatingView.unblockActions && this.originatingView.unblockActions();
    },
    getV2UrlPrefix: function() {
      var updatedData = Url.combine( this.ajaxConnector.connection.url.replace("/api/v1", "/api/v2"));
      return updatedData;
    }
  });

  return DocLinkIntEditableBehavior;

});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/documentlinkinteger/documentlinkintegerfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    return " aria-disabled=\"true\" ";
},"3":function(depth0,helpers,partials,data) {
    var helper;

  return " aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeMultiFieldAria || (depth0 != null ? depth0.readModeMultiFieldAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeMultiFieldAria","hash":{}}) : helper)))
    + "\" ";
},"5":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n                aria-label=\""
    + this.escapeExpression(((helper = (helper = helpers.readModeAria || (depth0 != null ? depth0.readModeAria : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"readModeAria","hash":{}}) : helper)))
    + "\"\r\n";
},"7":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "            <span  id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_link\">"
    + ((stack1 = ((helper = (helper = helpers.displayValue || (depth0 != null ? depth0.displayValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"displayValue","hash":{}}) : helper))) != null ? stack1 : "")
    + "</span>\r\n";
},"9":function(depth0,helpers,partials,data) {
    var helper;

  return "            <span class=\"placeholder\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.noValue || (depth0 != null ? depth0.noValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"noValue","hash":{}}) : helper)))
    + "\" id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_link\">"
    + this.escapeExpression(((helper = (helper = helpers.emptyLabel || (depth0 != null ? depth0.emptyLabel : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"emptyLabel","hash":{}}) : helper)))
    + "</span>\r\n";
},"11":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(12, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"12":function(depth0,helpers,partials,data) {
    var helper;

  return "      	<div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1;

  return "<div class=\"cs-field-read document-link-integer-field\">\r\n  <div class=\"cs-field-read-inner\">\r\n    <div class=\"btn-container\">\r\n      \r\n        <button        \r\n          "
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.readonly : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "\r\n          "
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.multiFieldLabel : depth0),{"name":"if","hash":{},"fn":this.program(3, data, 0),"inverse":this.program(5, data, 0)})) != null ? stack1 : "")
    + "        >\r\n"
    + ((stack1 = helpers["if"].call(depth0,(depth0 != null ? depth0.hasData : depth0),{"name":"if","hash":{},"fn":this.program(7, data, 0),"inverse":this.program(9, data, 0)})) != null ? stack1 : "")
    + "        </button>\r\n    </div>\r\n    <div class=\"icon-container binf-hidden\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(11, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "    </div>\r\n  </div>\r\n</div>\r\n\r\n<!-- Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. -->";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_documentlinkinteger_documentlinkintegerfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/documentlinkinteger/documentlinkintegerfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/documentlinkinteger/pawddocumentlinkinteger.view',[
  'csui/lib/underscore',
  'csui/controls/form/impl/fields/csformfield.view',
  'pawdattributes/form/impl/fields/documentlinkinteger/documentlinkinteger.editable.behavior',
	'i18n!csui/controls/form/impl/nls/lang',
  'hbs!pawdattributes/form/impl/fields/documentlinkinteger/documentlinkintegerfield',
  'css!pawdattributes/form/impl/fields/documentlinkinteger/documentlinkintegerfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	
                          _,
                          FormFieldView,
                          DocLinkIntEditableBehavior,
													lang, 
													template
												) {
  "use strict";
  
  var PAWDDocLinkIndegerFieldView = FormFieldView.extend({

    constructor: function PAWDDocLinkIndegerFieldView(options) {
      
      // get additional options
      var _schema = options.alpaca.schema;
      this.attrsForDisplayed = ( _schema.attrsForDisplayed )?JSON.parse( _schema.attrsForDisplayed ) : [];
      this.attrsForSearch = ( _schema.attrsForSearch )?JSON.parse( _schema.attrsForSearch ) : [];
      this.makeCrossLink = ( _schema.makeCrossLink )?true:false;
      this.parentClassifications = ( _schema.parentClassifications )?_schema.parentClassifications:null;
      this.withVersions = ( _schema.withVersions )?true:false;
      this.node = options.alpacaField.connector.config.formView.node;

      this.referenceData = options.model.get("referenceData");
      // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
      // Override Base behavior
      // Inside base class occur same call, 
      // but function _.extend of "underscore" 
      // worked as "merge" therefore will implimennted overrided functionality.
      // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
      
      this.behaviors = _.extend({
        FormFieldEditable: {
          // overriden editable behavior class
          behaviorClass         : DocLinkIntEditableBehavior,
          // set options for class behavior
          context               : options.context,
          alpacaField           : options.alpacaField,
          attrsForDisplayed     : this.attrsForDisplayed,
          attrsForSearch        : this.attrsForSearch,
          makeCrossLink         : this.makeCrossLink,
          parentClassifications : this.parentClassifications,
          withVersions          : this.withVersions,
          node                  : this.node
        }
      }, this.behaviors);

      FormFieldView.apply(this, arguments);
    },    
    ui:{
      dictDisplayName: '.document-link-integer-field'
    },
    events: {
      'keypress @ui.readField': 'onKeyPressRead',
      'mouseover @ui.dictDisplayName': 'showEditIcon',
      'mouseleave @ui.dictDisplayName': 'hideEditIcon'
    },

    showEditIcon: function () {
      var applyAllIcon = this.$el.find(".icon-container");
      if (applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon[0].classList.remove("binf-hidden");
      }
      return;
    },

    hideEditIcon: function () {
      var applyAllIcon = this.$el.find(".icon-container");
      if (!applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon.addClass('binf-hidden');
      }
      return;
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        inputType: 'text',
        displayValue: ( this.referenceData )?"<a href='" + this.referenceData.link + "'>" + this.referenceData.name + "</a>":'',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    },
    onKeyPressRead: function (event) {

    },

    setStateWrite: function (validate, focus, prevState) {
      return true; // we did all
    },

    allowEditOnEnter: function () {
      var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      return true;
    },

    allowEditOnClickReadArea: function () {
	    var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      return true;
    },

    getEditValue: function () {
      var val = this.ui.writeField.val();
      return val;
    }
  } );

  return PAWDDocLinkIndegerFieldView;
});

csui.define('pawdattributes/models/node.server.adaptor.mixin',[
  'csui/lib/underscore', 'csui/utils/url'
], function (_, Url) {
  'use strict';
  var ServerAdaptorMixin = {
    mixin: function (prototype) {
      return _.extend(prototype, {
        makeServerAdaptor: function (options) {
          return this;
        },
        urlRoot: function () {
          var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
          return Url.combine(apiBase, '/kponodes/getNodeName');
        },
        url: function () {
          var id = this.get('nodeid'),  url;
          var idClause   = "id=" + id,
              finalClauses;
          
          finalClauses  = Url.combineQueryString( idClause );
          
          url = Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
          return url;
        },

        parse: function (response) {
          var ret = {};
          if( response.results ) {
            ret = response.results.data;
          } else {
            ret = null;
          }
          return ret;
        }
      });
    }
  };
  return ServerAdaptorMixin;
});

csui.define('pawdattributes/models/nodeItem',['csui/lib/backbone',
'csui/models/mixins/resource/resource.mixin',
'pawdattributes/models/node.server.adaptor.mixin'
], function ( Backbone, 
              ResourceMixin,
              ServerAdaptorMixin) {
    'use strict';

  var NodeItemModel = Backbone.Model.extend({
    constructor: function NodeItemModel( attributes, options) {
      Backbone.Model.prototype.constructor.call(this, attributes, options);
     
      this.makeResource(options)
          .makeServerAdaptor(options);
    },

    clone: function () {
      return new this.constructor(this.attributes, {
        connector: this.connector
      });
    }
  });
  ResourceMixin.mixin(NodeItemModel.prototype);
  ServerAdaptorMixin.mixin(NodeItemModel.prototype);

  return NodeItemModel;
});
csui.define('pawdattributes/utils/contexts/factories/nodeItem',['module', 'csui/lib/underscore', 'csui/lib/backbone',
  'csui/utils/contexts/factories/factory', 
  'csui/utils/contexts/factories/connector',
  'pawdattributes/models/nodeItem'
], function (module, _, Backbone, ModelFactory, ConnectorFactory, NodeItemModel) {
  'use strict';

  var NodeItemModelFactory = ModelFactory.extend({

    propertyPrefix: 'nodeItem',

    constructor: function NodeItemModelFactory( context, options ) {
      ModelFactory.prototype.constructor.apply(this, arguments);
      
      var connector = context.getObject(ConnectorFactory, options),
          config = module.config();
      var node = new NodeItemModel(options.attributes, _.defaults({
        connector: connector
      }, config.options));
      this.property = node;
    },

    isFetchable: function () {
      return this.property.isFetchable();
    },

    fetch: function (options) {
      return this.property.fetch(options);
    }
  });

  return NodeItemModelFactory;
});
csui.define('pawdattributes/form/fields/documentlinkinteger/alpcsuipawddocumentlinkintegerfield',[
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/documentlinkinteger/pawddocumentlinkinteger.view',
  'pawdattributes/utils/contexts/factories/nodeItem'
], function (
      _, 
      $, 
      Backbone, 
      Marionette, 
      Alpaca,
      TextFieldView, 
      ReferenceNoneModelFactory ) {

  Alpaca.Fields.CsuiPAWDDocLinkIndegerField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDDocLinkIndegerField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      // There we check assigned value and do request if true.
      if ( !!this.data ) {
        this.fieldModel = this.connector.config.context.getModel( ReferenceNoneModelFactory, {
          attributes:{
            nodeid : this.data || null
          }
        });
        var that = this;
        this.fieldModel.ensureFetched().done(_.bind(function () {
          that.showField(that.fieldModel.attributes );
          that.field.parent().addClass("csui-field-" + that.getFieldType());
          if( !that.schema.isVisibleAttribute ){
            that.field.attr("hidden",true);
          }
        }));
      } else {
        this.showField();
        this.field.parent().addClass("csui-field-" + this.getFieldType());
        if( !this.schema.isVisibleAttribute ){
    	    this.field.attr("hidden",true);
        }
      }
    },

    showField: function ( referenceData ) {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        context: this.connector.config.context,
        model: new Backbone.Model({
          data: this.data,
          referenceData: ( referenceData )?referenceData:null,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawddocumentlinkinteger', Alpaca.Fields.CsuiPAWDDocLinkIndegerField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawddocumentlinkinteger', Alpaca.Fields.CsuiPAWDDocLinkIndegerField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDDocLinkIndegerField;
});

csui.define('pawdattributes/utils/common/base64',[], 
    function () {
        return {
            // private property
            _keyStr : "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=",
      
            // public method for encoding
            encode : function (input) {
                var output = "";
                var chr1, chr2, chr3, enc1, enc2, enc3, enc4;
                var i = 0;
      
                input = this._utf8_encode(input);
      
                while (i < input.length) {
      
                    chr1 = input.charCodeAt(i++);
                    chr2 = input.charCodeAt(i++);
                    chr3 = input.charCodeAt(i++);
      
                    enc1 = chr1 >> 2;
                    enc2 = ((chr1 & 3) << 4) | (chr2 >> 4);
                    enc3 = ((chr2 & 15) << 2) | (chr3 >> 6);
                    enc4 = chr3 & 63;
      
                    if (isNaN(chr2)) {
                        enc3 = enc4 = 64;
                    } else if (isNaN(chr3)) {
                        enc4 = 64;
                    }
      
                    output = output +
                    this._keyStr.charAt(enc1) + this._keyStr.charAt(enc2) +
                    this._keyStr.charAt(enc3) + this._keyStr.charAt(enc4);
      
                }      
                return output;
            },
      
            // public method for decoding
            decode : function (input) {
                var output = "";
                var chr1, chr2, chr3;
                var enc1, enc2, enc3, enc4;
                var i = 0;
      
                input = input.replace(/\\+\\+[++^A-Za-z0-9+/=]/g, "");
      
                while (i < input.length) {      
                    enc1 = this._keyStr.indexOf(input.charAt(i++));
                    enc2 = this._keyStr.indexOf(input.charAt(i++));
                    enc3 = this._keyStr.indexOf(input.charAt(i++));
                    enc4 = this._keyStr.indexOf(input.charAt(i++));
      
                    chr1 = (enc1 << 2) | (enc2 >> 4);
                    chr2 = ((enc2 & 15) << 4) | (enc3 >> 2);
                    chr3 = ((enc3 & 3) << 6) | enc4;
      
                    output = output + String.fromCharCode(chr1);
      
                    if (enc3 != 64) {
                        output = output + String.fromCharCode(chr2);
                    }
                    if (enc4 != 64) {
                        output = output + String.fromCharCode(chr3);
                    }
                }
                return output;
            },
      
            // private method for UTF-8 encoding
            _utf8_encode : function (string) {
                string = string.replace(/rn/g,"n");
                var utftext = "";
      
                for (var n = 0; n < string.length; n++) {
                    var c = string.charCodeAt(n);
                    if (c < 128) {
                        utftext += String.fromCharCode(c);
                    }
                    else {
                        if( ( c > 127 ) && ( c < 2048 ) ) {
                            utftext += String.fromCharCode((c >> 6) | 192);
                            utftext += String.fromCharCode((c & 63) | 128);
                        } else {
                            utftext += String.fromCharCode((c >> 12) | 224);
                            utftext += String.fromCharCode(((c >> 6) & 63) | 128);
                            utftext += String.fromCharCode((c & 63) | 128);
                        }
                    }
                }
                return utftext;
            },
            // private method for UTF-8 decoding
            _utf8_decode : function (utftext) {
                var string = "";
                var i = 0;
                var c = 0, c1 = 0,  c2 = 0, c3 = 0;
              
                while ( i < utftext.length ) {
      
                    c = utftext.charCodeAt(i);
                    if (c < 128) {
                        string += String.fromCharCode(c);
                        i++;
                    } else { 
                        if((c > 191) && (c < 224)) {
                            c2 = utftext.charCodeAt(i+1);
                            string += String.fromCharCode(((c & 31) << 6) | (c2 & 63));
                            i += 2;
                        }  else {
                            c2 = utftext.charCodeAt(i+1);
                            c3 = utftext.charCodeAt(i+2);
                            string += String.fromCharCode(((c & 15) << 12) | ((c & 63) << 6) | (c & 63));			            
                            i += 3;
                        }
                    }
                }
                return string;
            }
        };
    }
);
csui.define('pawdattributes/form/fields/pawdstringsqlpopup/models/pickeritems',[
  'csui/lib/underscore', 
  'csui/lib/backbone',
  'csui/utils/url',
  'csui/models/mixins/resource/resource.mixin',
  'pawdattributes/utils/common/base64'
], function (_, Backbone, Url,
  ResourceMixin, Base64 ) {

  'use strict';

  var ItemCollection = Backbone.Collection.extend({

    constructor: function ItemCollection(models, options) {

      Backbone.Collection.prototype.constructor.apply(this, arguments);
      this.makeResource(options);
      options || (options = {});
      this.limit = options.limit || 10;
      this.query = options.query || "";
      this.sqlQuery = options.sqlQuery || "";
      this.node = options.node;
    },
    model: Backbone.Model.extend({ id: null, name:'' }),
    clone: function () {
      return new this.constructor(this.models, {
        connector: this.connector,
        limit: this.limit,
        query: this.query,
        sqlQuery: this.sqlQuery
      });
    },

    urlRoot: function () {
      var apiBase = new Url(this.connector.connection.url).getApiBase('v2');
      return Url.combine(apiBase, "pawdattributes/geSqlPopUpData");
    },

    url: function () {
      
      if( this.node ){
        var nodeId = this.node.get( 'id '),
            volumeId = this.node.get( 'volume_id' );
        // replace tags {DataID}, {OwnerID}
        this.sqlQuery = this.sqlQuery.replace( new RegExp('{DataID}', 'g'), nodeId );
        this.sqlQuery = this.sqlQuery.replace( new RegExp('{OwnerID}', 'g'), volumeId );
      }
      var limitClause     = "limit=" + this.limit,
          queryClause     = "query=" + encodeURIComponent(this.query),
          sqlQueryClause  = "sqlQuery=" + encodeURIComponent(Base64.encode(this.sqlQuery)),
          finalClauses;
      
      finalClauses  = Url.combineQueryString(limitClause, queryClause,sqlQueryClause );
      return Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
    },

    parse: function (response) {
      if (!_.isEmpty(response.results)) {
        var i, ret = [];
        if( response.results.data && response.results.data.length > 0 ){
          var keys = Object.keys(response.results.data[0]);
          for( i = 0; i<response.results.data.length; i++){
            if( keys.length > 0 ) {
              ret.push( {"id" : i, "name":response.results.data[i][keys[0]] });
            }
          }
          return ret;
        }
      }
      return null;
    }
  });
  ResourceMixin.mixin(ItemCollection.prototype);
  return ItemCollection;
});

csui.define('pawdattributes/form/fields/pawdstringsqlpopup/sqlpopuppicker/sqlpopuppicker.view',[
    'csui/lib/underscore',
    'csui/utils/contexts/factories/connector',
    'pawdattributes/form/fields/common/popupsqlpicker/picker/picker.view',
    'pawdattributes/form/fields/pawdstringsqlpopup/models/pickeritems',
    'csui/lib/bootstrap3-typeahead',
    'csui/lib/jquery.when.all'
  ], function (   _,
                  ConnectorFactory,
                  CommonSqlPopUpPickerView,
                  PickerCollection
              ) {
  var SqlPopUpPickerView = CommonSqlPopUpPickerView.extend({
    constructor: function SqlPopUpPickerView(options) {
      
      var connector = options.context.getObject(ConnectorFactory);
      this.node = options.node;

      options.collection = new PickerCollection(undefined, {
        connector: connector,
        memberFilter: options.memberFilter,
        expandFields: options.expandFields,
        limit: options.limit,
        sqlQuery: options.sqlQuery,
        node: ( this.node || null ),
        comparator: function (item) {
          return item.get('name').toLowerCase();
        }
      });
      CommonSqlPopUpPickerView.apply(this, arguments);
    }
  });
  return SqlPopUpPickerView;
});
  
csui.define('pawdattributes/form/fields/pawdstringsqlpopup/pawdsqlpopupfield.view',['csui/lib/underscore',
  'csui/utils/base',
  'pawdattributes/form/fields/common/popupsqlpicker/commonpopupsqlfield.view',
  'pawdattributes/form/fields/pawdstringsqlpopup/sqlpopuppicker/sqlpopuppicker.view',
	'csui/utils/contexts/factories/connector',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	
    _, 
    base,
    CommonSqlPopUpFieldView, 
    SqlPopUpPickerView,
    ConnectorFactory
  ) {         
  var PAWDStringSqlPopUpFieldView = CommonSqlPopUpFieldView.extend({

    constructor: function PAWDStringSqlPopUpFieldView(options) {
      CommonSqlPopUpFieldView.apply(this, arguments);
      this.connector = this.options.context.getObject(ConnectorFactory);
      this.dropdownMenuVisible = false;
      this.isInPopover = false;
      this.node = options.node;
    },

    onRender: function () {

      this.data = this.model.get('data');
      this.editValue = this.data;
      this.curVal = this.editValue;
      var schema = this.model.get('schema');

      this.pickerView = new SqlPopUpPickerView({
        context: this.options.context,
        prettyScrolling: true,
        limit: 20,
        node: this.node,
        sqlQuery: schema.Query,
        id: _.uniqueId(this.model.get('id')),
        id_input: this.model.get('id'),
        isRequired: this.options.alpacaField && this.options.alpacaField.isRequired(),
        descriptionId: this.options ? this.options.descriptionId : ''
      });
      this.listenTo(this.pickerView, 'item:change', this.onItemChange);
      this.listenTo(this.pickerView, 'picker:open', this.ondictrpickerOpen);
      this.listenTo(this.pickerView, 'picker:close', this.ondictrpickerClose);
      this.listenTo(this.pickerView, 'render', this.disableField);

      this.pickedValueIsSelected = true;
      this.dialogOpen = false;

      this.ui.pickerContainer.append(this.pickerView.$el);
      this.ui.writeField = this.$el.find('.picker-container input');
      this.getEditableBehavior().ui.writeField = this.ui.writeField;

      if (this.data) {
        this.pickerView.model.set(this.data);  // write field
        this._keyboardNavigationNotification();        
      }
      this.pickerView.render();
    },

    className: 'cs-formfield cs-kpo-popup-pickerfield',

    setStateWrite: function (validate, focus, prevState) {
      var that = this;
      var data = (this.mode === 'writeonly') ? this.getEditValue() :
                 ( ( prevState === 'read' ) ? this.model.get('data') : this.getEditValue() );
      this.pickerView.model.set(_.extend({}, {
        display_name: base.formatMemberName(data)
      }));
      this.pickerView.render();
      this.getStatesBehavior()._setStateWrite(validate, focus);
      focus && that.$('.picker-container input').focus().select();
      this.editValue = data;
      return true; // we did all
    },

    getEditValue: function () {
      var fieldValue = this.pickerView.$el.find('input').val();
      if (!fieldValue) {
        this.editValue = fieldValue;
      }

      if (this.pickedValueIsSelected) {
        this.pickerView.$el.find('input').val(base.formatMemberName(this.editValue));
      }
      return this.editValue;
    },

    _getChangeValue: function () {
      return this.model.get('data');
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },
    
    allowEditOnEnter: function() {
        var schema = this.model.get("schema");
        if (!schema.isAvailableAttribute) {
            return false;
        }
        var canChangeToEditMode = !(this.mode !== 'readonly' && !!this.dialogOpen);
        this.dialogOpen = false;
        return canChangeToEditMode || !(!!this.model.get('data'));
    },

    _getChangeEventValue: function () {
      var ret = this.getValue();
      return ret;
    }
  });
  return PAWDStringSqlPopUpFieldView;
});

csui.define('pawdattributes/form/fields/pawdstringsqlpopup/alpcsuipawdsqlpopupfield',[
  'csui/lib/underscore', 
  'csui/lib/jquery', 
  'csui/lib/backbone',
  'csui/lib/marionette', 
  'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/pawdstringsqlpopup/pawdsqlpopupfield.view',
  'pawdattributes/form/fields/common/popupsqlpicker/alpcsuicommonpopupsqlfield', // for ability inherrit of object
], function ( 
    _, 
    $, 
    Backbone, 
    Marionette, 
    Alpaca, 
    StringSqlPopUpFieldView 
  ) {

Alpaca.Fields.CsuiPAWDStringSqlPopUpField = Alpaca.Fields.CsuiPAWDCommonSqlPopUpField.extend({

  constructor: function CsuiPAWDStringSqlPopUpField(container, data, options, schema, view, connector,
      onError) {
    this.base(container, data, options, schema, view, connector, onError);
  },

  getFieldType: function () {
    return 'pawdstringsqlpopup';
  },
  _retriveCurrentData: function() {

  },
  postRender: function (callback) {
    this.base(callback); // exclude ( parent post render )
    this.showField();
    this.field.parent().addClass("csui-field-" + this.getFieldType());
    if( !this.schema.isVisibleAttribute ){
      this.field.attr("hidden",true);
    }
  },
  showField: function () {
    var id = this.id;
    var id4Label, id4Description = this.options ? this.options.descriptionId : '',
        labelElement             = $(this.field[0]).find('label');

    if (labelElement && labelElement.length==1) {
      id4Label = labelElement.attr('for') + "Label";
      labelElement.attr('id', id4Label);
    }
    this.node = ( this.connector && this.connector.config && this.connector.config.formView && this.connector.config.formView.node )?this.connector.config.formView.node:null;
    this.fieldView = new StringSqlPopUpFieldView({
      context: this.connector.config.context,
      node:this.node,
      data: this.data,
      applyFlag: this.options.applyFlag,
      model: new Backbone.Model({
        data: this.data,
        options: this.options,
        schema: this.schema,
        inputType: 'text',
        id: id // <input type=text
      }),
      id: _.uniqueId(id), // wrapper <div>
      alpacaField: this,
      labelId: id4Label,
      descriptionId: id4Description,
      value: this.data,
      readonly: true,
      dataId: this.name,
      path: this.path, 
      alpaca: {
        data: this.data,
        options: this.options,
        schema: this.schema
      }
    });
    var $field = $('<div>').addClass('alpaca-control');
    this.getControlEl().replaceWith($field);
    this.region = new Marionette.Region({el: $field});
    this.region.show(this.fieldView);
    return;
  },
  getValue: function () {    
    return this.data;
  },

  setValueAndValidate: function (value, validate) {
    var val = ( value && value.name )?value.name:'';
    this.setValue( val );
    var bIsValid = true;
    if (validate) {
      bIsValid = this.validate();
      this.refreshValidationState(false);
    } else {
      this.fieldView.$el.trigger($.Event('field:invalid'));
    }
    return bIsValid;
  }
});

Alpaca.registerFieldClass("pawdstringsqlpopup", Alpaca.Fields.CsuiPAWDStringSqlPopUpField);
return $.alpaca.Fields.CsuiPAWDStringSqlPopUpField;
});

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/saprequest/pawdsaprequestfield',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var helper;

  return "<span id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_dataContainer\">\r\n    \r\n</span>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_iconContainer\" class=\"icon-container\">\r\n    <div class=\"kpo-icon-loading kpo-inline-long-icon\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.save || (depth0 != null ? depth0.save : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"save","hash":{}}) : helper)))
    + "\"></div>\r\n</div>\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "<div id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_errorContainer\" class=\"kpo-error-container\">\r\n    \r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_saprequest_pawdsaprequestfield', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/saprequest/pawdsaprequestfield',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/saprequest/pawdsaprequest.view',['csui/lib/underscore', 'csui/lib/jquery', 
  'csui/controls/form/impl/fields/csformfield.view',
  'csui/utils/url',
  'csui/utils/contexts/factories/connector',
	'i18n!csui/controls/form/impl/nls/lang',
  'hbs!pawdattributes/form/impl/fields/saprequest/pawdsaprequestfield',
  'css!pawdattributes/form/impl/fields/saprequest/pawdsaprequestfield',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	_, $, 
                          FormFieldView, 
                          Url,
                          ConnectorFactory,
													lang, 
													template
												) {
  "use strict";
  
  var PAWDSAPRequestFieldView = FormFieldView.extend({

    constructor: function PAWDSAPRequestFieldView(options) {
      FormFieldView.apply(this, arguments);
      this.connector = this.model.get('connector');
      this.schema = this.model.get('schema');
      this.modelId = this.model.get('id');
      this.ajaxConnector = this.connector.config.formView.node.connector;
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        inputType: 'text',
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },

    getV2UrlPrefix: function() {
      var connector = this.connector.config.context.getObject(ConnectorFactory);
      var updatedData = Url.combine(connector.connection.url.replace("/api/v1", "/api/v2"));
      return updatedData;
    },
    
    addSpaces: function (nStr) {
			var DelimiterDecimal = this.schema.DelimiterDecimal;
			if( !DelimiterDecimal ) {
				DelimiterDecimal = '.';
			}
			var DelimiterDigits = this.schema.DelimiterDigits;
			if( !DelimiterDigits ) {
				DelimiterDigits = ' ';
			}
			nStr += '';
			var x = nStr.split('.');
			var x1 = x[0];
			
			var x2 = x.length > 1 ? DelimiterDecimal + x[1] : '';
			var rgx = /(\d+)(\d{3})/;
			while (rgx.test(x1)) {
				x1 = x1.replace(rgx, '$1' + DelimiterDigits + '$2');
			}
			return x1 + x2;
    },

    afterShow: function(){
      var self = this;
      var nodeId = null, parentId = null;
      self.node = ( self.connector && self.connector.config && self.connector.config.formView && self.connector.config.formView.node )?self.connector.config.formView.node:null;
      if( self.node ){
        nodeId = self.node.get( 'id' );
        parentId = self.node.get( 'parent_id' );
      }

      return self.ajaxConnector
      .makeAjaxCall( {
        type: 'POST',
        url: Url.combine( self.getV2UrlPrefix(), 'pawdattributes', 'getSAPRequestValue' ),
        data: {
            'objID': (nodeId)?nodeId.toString():'',
            'parentID': (parentId)?parentId.toString():'',
            'RFCInputAttributeValue': (self.schema.RFCInputAttributeValue)?self.schema.RFCInputAttributeValue:'',
            'RFCInputCategoryValue': (self.schema.RFCInputCategoryValue)?self.schema.RFCInputCategoryValue:'',
            'SAPSystemID': (self.schema.SAPSystemID)?self.schema.SAPSystemID:'',
            'RFCName': (self.schema.RFCName)?self.schema.RFCName:'',
            'RFCOutputData': (self.schema.RFCOutputData)?self.schema.RFCOutputData:'',
            'RFCInputParam': (self.schema.RFCInputParam)?self.schema.RFCInputParam:''
        }
      } )
      .done( _.bind( function( response ) {
        var res =  response.results;
        if( res.SAPreturn ) {
          if( res.SAPreturnRaw ) {
            var i = 0, v = "",
                keys = Object.keys( res.SAPreturnRaw );
            for( i = 0; i < keys.length; i++ ) {
              var key = keys[i];
              v += key + ' : ' + self.addSpaces( res.SAPreturnRaw[key].toString() ) + '</br>';
            }
            $( '#'+ self.modelId + '_dataContainer' ).html( v );
          } else {
            $( '#'+ self.modelId + '_dataContainer' ).html( res.SAPreturn );
          }
        } else {
          $( '#'+ self.modelId + '_dataContainer' ).html( '' );
        }
      }, this ) )
      .fail( _.bind( function( jqxhr ) {
        var errMsg = jqxhr.responseJSON.error;
        $( '#'+ self.modelId + '_errorContainer' ).css( "display", "block" );
        $( '#'+ self.modelId + '_errorContainer' ).html(errMsg);
        self.errorMsg = errMsg;
      }, this ) )
      .always( _.bind(function() {        
        $( '#'+ self.modelId + '_iconContainer' ).css( "display", "none" );
      }, this ) );
    },

    onShow:function(){
      var self = this;
      this.listenTo(this, 'readyToShow', this.afterShow );
      this.checkChowInterval = setInterval(function(){
        if($( '#'+ self.modelId + '_dataContainer').length > 0 ){
          self.trigger( "readyToShow" );
          clearInterval( self.checkChowInterval );
        }
      }, 200 );
    },

    allowEditOnEnter: function () {
      return false;
    },

    allowEditOnClickReadArea: function () {
      return false;
    },

    getEditValue: function () {
      var val = this.ui.writeField.val();
      return val;
    }
  } );

  return PAWDSAPRequestFieldView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */
//'csui/controls/form/fields/textfield.view',
csui.define('pawdattributes/form/fields/saprequest/alpcsuipawdsaprequestfield',[
	'module', 
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca', 
	'csui/models/form',
  'pawdattributes/form/fields/saprequest/pawdsaprequest.view',
  
  'csui/utils/base'
], function (module, _, $, Backbone, Marionette, Alpaca, FormModel, TextFieldView, base) {

  Alpaca.Fields.CsuiPAWDSAPRequestField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDSAPRequestField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);      
      this.errorMsg = '';
    },

    getFieldType: function () {
      return 'text';
    },
    
    postRender: function( callback ) {
      this.base( callback );
      this.showField();
    },

    showField: function () {
      var id = this.id;
      var id4Label, id4Description = this.options ? this.options.descriptionId : '',
          labelElement             = $(this.field[0]).find('label');

      if (labelElement && labelElement.length==1) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      this.fieldView = new TextFieldView({
        model: new Backbone.Model({
          data: this.data,
          error: this.errorMsg,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id,  // <input type=text
          connector: this.connector,
          schema: this.schema
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
      
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass('pawdsaprequest', Alpaca.Fields.CsuiPAWDSAPRequestField, 'bootstrap-csui');
  Alpaca.registerFieldClass('pawdsaprequest', Alpaca.Fields.CsuiPAWDSAPRequestField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDSAPRequestField;
});

csui.define('pawdattributes/models/sapdata.server.adaptor.mixin',[
  'csui/lib/underscore', 
  'csui/utils/url'  
], function (_, Url) {
  'use strict';
  var ServerAdaptorMixin = {
    mixin: function (prototype) {
      return _.extend(prototype, {
        makeServerAdaptor: function (options) {
          this.schema = options.schema;
          this.node = options.node;
          this.mappingData =  ( this.schema.DataMapping ) ? JSON.parse( this.schema.DataMapping ) : null;
          return this;
        },
        urlRoot: function () {
          var apiBase = new Url( this.connector.connection.url ).getApiBase('v2');
          return Url.combine( apiBase, '/pawdattributes/getSAPTableData' );
        },
        url: function () {
          var schema = this.schema;
          var objId = this.node.get('id'),  url;
          var cacheID = (schema.cacheID)?schema.cacheID:0;
          var objIdClause           = "objID=" + ((!!objId)?objId.toString():'0');
          var SAPSystemIDClause     = "SAPSystemID=" + (( !!schema.SAPSystemID )?schema.SAPSystemID:'');
          var RFCNameClauseClause   = "RFCName=" + (( !!schema.RFCName )?schema.RFCName:'');
          var RFCOutputParamClause  = "RFCOutputParam=" + (( !!schema.RFCOutputParam )?schema.RFCOutputParam:'');
          var RFCInputParamClause  = "RFCInputParam=" + (( !!schema.RFCInputParam )?schema.RFCInputParam:'');
          var RFCInputAttributeValueClause  = "RFCInputAttributeValue=" + (( !!schema.RFCInputAttributeValue )?schema.RFCInputAttributeValue.toString():'0');
          var RFCInputCategoryValueClause  = "RFCInputCategoryValue=" + (( !!schema.RFCInputCategoryValue )?schema.RFCInputCategoryValue.toString():'0');
          var locationCurrentObjClause  = "locationCurrentObj=" + (( !!schema.locationCurrentObj )?'1':'0');
          var LinkAttrInCurCatClause  = "LinkAttrInCurCat=" + (( !!schema.LinkAttrInCurCat )?'1':'0');
          var cacheIDClause  = "cacheID=" + (( !!cacheID )?cacheID.toString():'0');
          var finalClauses;
          
          finalClauses  = Url.combineQueryString( objIdClause, SAPSystemIDClause, RFCNameClauseClause, RFCOutputParamClause, RFCInputParamClause, RFCInputAttributeValueClause, RFCInputCategoryValueClause, locationCurrentObjClause, LinkAttrInCurCatClause, cacheIDClause );
          
          url = Url.appendQuery(_.result(this, "urlRoot"), finalClauses);
          return url;
        },

        getTableDataOfRawData:  function( rawData, dataMapping ){
          var header = [];
          var odd = true;
          var mapObj = _.find( dataMapping, {"selected": true } );
          if ( mapObj && mapObj.fieldName && mapObj.viewFieldName ) {
            var fieldName = mapObj.fieldName, viewFieldName = mapObj.viewFieldName;
            var valuesData = [];
            _.forEach( rawData, function( item ) {
              if( item[ fieldName ] != undefined && item[ fieldName ] != null ){
                var buf1 =[], selectedValue = "";                
                for ( var a in item ){
                  var obj = _.find( dataMapping,{ "fieldName": a } );
                  if( obj ) {    										
                    
                    var obj1 = _.find( header, {"fieldName": a });
                    if( !obj1 ) {
                      if( obj.viewFieldName && obj.fieldName ){
                        header.push( {
                            "title": obj.viewFieldName,
                            "fieldName":obj.fieldName,
                            "selected":obj.selected
                          } );
                      }
                    }
                  }
                }
                var endItem={};
                var endHeader = [];
                _.forEach( dataMapping, function( he ) {
                  var te = _.find( header, {"fieldName": he.fieldName });
                  if( te ) {
                    endHeader.push( te );
                    endItem[ he.fieldName ] = item[ he.fieldName ]
                  }
                } )
                header = endHeader;
                // work elements
                for (a in endItem ){
                  var obj = _.find( header,{ "fieldName": a } );
                  if( obj ) {
                    var el = {};
                    //var selectedMValue = []
                    //_.forEach( header, function( he ) {
                    //  if( he.selected ) {
                    //    selectedMValue.push( { "value":endItem[ he.fieldName ], "viewFieldName": he.viewFieldName, "fieldName": he.fieldName, } );
                    //  }
                    //} );
                    el['val'] = endItem[a];
                    //el['paramName'] = a;
                    //el['viewParamName'] = obj.viewFieldName;
                    //el['selectedValue'] = JSON.stringify( selectedMValue );//endItem[ mapObj.fieldName ];
                    //el['selected'] = obj.selected;
                    
                    //if( mapObj.fieldName === a ) {
                    //  selectedValue =  JSON.stringify( selectedMValue );//el['val'];
                    //  el['selectedValue'] = selectedValue;
                    //}
                    //buf1.push(el);
                    buf1.push( el['val'] );
                  }
                }
                //if( odd ){
                //  odd = false;
                //} else {
                //  odd = true;
                //}
                //valuesData.push( {"value":{"data":buf1 }, "selectedValue":selectedValue, "odd": odd } );
                valuesData.push( buf1 );
              }
            });    						
            if( valuesData.length > 0 ) {
              var tableData = { "header": header,"data": valuesData };
              return tableData;
            } else {
              throw new Error( 'No data to display.' );
            }
          } else {
            throw new Error( 'Incorrect attribute settings. (Wrong mapping parameters.)' );
          }
         
        },

        parse: function (response) {
          var ret = {};
          if( response.results.ok ) {
            if( response.results.data ) {
              //columns:[{ "title": "-Name-"}, { "title": "-Age-"},{ "title": "-Sex-"}, { "title": "-Occupation-"}]
              var data = response.results.data;
              try {
                var tableData = this.getTableDataOfRawData( data, this.mappingData );
                return {
                  errMsg : '',
                  data : tableData
                }
              } catch( e ) {
                return {
                  errMsg : e.message,
                  data : null
                }
              }
            } else {
              var apiBase = new Url( this.connector.connection.url ).getApiBase('v2');
              return {
                errMsg : String.format('Undefined error. Incorrect response (%1)', Url.combine( apiBase, '/pawdattributes/getSAPTableData' )),
                data : null
              };
            }
          } else {
            return {
              errMsg : response.results.errMsg,
              data : null
            };
          }
        }
      });
    }
  };
  return ServerAdaptorMixin;
});

csui.define('pawdattributes/models/sapdata',['csui/lib/backbone',
'csui/models/mixins/resource/resource.mixin',
'pawdattributes/models/sapdata.server.adaptor.mixin'
], function ( Backbone, 
              ResourceMixin,
              ServerAdaptorMixin) {
    'use strict';

  var DataModel = Backbone.Model.extend({
    constructor: function DataModel( attributes, options) {
      Backbone.Model.prototype.constructor.call(this, attributes, options);
     
      this.makeResource(options)
          .makeServerAdaptor(options);
    },

    clone: function () {
      return new this.constructor(this.attributes, {
        connector: this.connector,
        schema: this.schema,
        node:this.node
      });
    }
  });
  ResourceMixin.mixin(DataModel.prototype);
  ServerAdaptorMixin.mixin(DataModel.prototype);

  return DataModel;
});
csui.define('pawdattributes/utils/contexts/factories/saptabledata',['module', 'csui/lib/underscore', 'csui/lib/backbone',
  'csui/utils/contexts/factories/factory', 
  'csui/utils/contexts/factories/connector',
  'pawdattributes/models/sapdata'
], function (module, _, Backbone, ModelFactory, ConnectorFactory, SAPDataModel) {
  'use strict';

  var SapDataModelFactory = ModelFactory.extend({

    propertyPrefix: 'nodeItem',

    constructor: function SapDataModelFactory( context, options ) {
      ModelFactory.prototype.constructor.apply(this, arguments);
      
      var connector = context.getObject(ConnectorFactory, options),
          config = module.config();
      var node = new SAPDataModel(options.attributes, _.defaults({
        connector: connector,
        schema: this.options.schema,
        node:  this.options.node
      }, config.options));
      this.property = node;
    },

    isFetchable: function () {
      return this.property.isFetchable();
    },

    fetch: function (options) {
      return this.property.fetch(options);
    }
  });

  return SapDataModelFactory;
});

/* START_TEMPLATE */
csui.define('hbs!pawdattributes/dialogs/saprequestselectdialog/dialog',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var helper;

  return "\r\n\r\n<div id=\"kpo-search-container\" class=\"kpo-search-container\">\r\n  \r\n  <div id=\""
    + this.escapeExpression(((helper = (helper = helpers.fieldId || (depth0 != null ? depth0.fieldId : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"fieldId","hash":{}}) : helper)))
    + "_loader\" class=\"load-container\">\r\n    <div class=\"outer-border\">\r\n      <div class=\"loader\"></div>\r\n      <div class=\"binf-sr-only\" aria-live=\"polite\" aria-busy=\"true\">\r\n        Loading data, please wait.\r\n      </div>\r\n    </div>\r\n  </div>\r\n\r\n  <div id=\"kpo-search-result\" class=\"kpo-search-result\">\r\n    <div id=\""
    + this.escapeExpression(((helper = (helper = helpers.fieldId || (depth0 != null ? depth0.fieldId : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"fieldId","hash":{}}) : helper)))
    + "_error\"  class=\"display\" style=\"width:100%;color:red; font-weight:bold; font-size: medium;\"></div>\r\n    <table id=\""
    + this.escapeExpression(((helper = (helper = helpers.fieldId || (depth0 != null ? depth0.fieldId : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"fieldId","hash":{}}) : helper)))
    + "_dataTable\"  class=\"display\" style=\"width:100%\">\r\n    </table>\r\n  </div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_dialogs_saprequestselectdialog_dialog', t);
return t;
});
/* END_TEMPLATE */
;
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/dialogs/saprequestselectdialog/dialog.view',[
  "csui/lib/jquery", 
  "csui/lib/underscore", 
  "csui/lib/marionette",
  'csui/utils/url',
  'pawdattributes/utils/contexts/factories/saptabledata',
  "hbs!pawdattributes/dialogs/saprequestselectdialog/dialog",
  "csui/controls/mixins/layoutview.events.propagation/layoutview.events.propagation.mixin"  
], function (  
        $, 
        _, 
        Marionette,
        Url, 
        SapDataModelFactory,
        template, 
        LayoutViewEventsPropagationMixin ) {

  var SAPValuesDialogView = Marionette.LayoutView.extend({

    template: template,

    regions: {
      searchTypeRegion: '#kpo-search-container > div.kpo-search-type',
      searchFilterRegion: '#kpo-search-container > div.kpo-search-filter',
      searchResultRegion: '#kpo-search-container > div.kpo-search-result',
    },

    ui: {
      searchFilterBox: "#kpo-search-filter",
      searchResultBox: "#kpo-search-result"
    },

    constructor: function SAPValuesDialogView(options) {
      options || (options = {});
      
      Marionette.LayoutView.prototype.constructor.call(this, options);

      this.propagateEventsToRegions();

      this.originatingView = this.options.alpacaField.connector.config.formView.options.originatingView;
      this.connector = this.options.alpacaField.connector;
      this.ajaxConnector = this.connector.config.formView.node.connector;
      this.schema = options.schema;
      
      this.alpacaField            = options.alpacaField;
      this.node                   = options.node;

      this.selectedRow = [];
      this.header = [];
      this.dialogModel = this.connector.config.context.getModel( SapDataModelFactory, {
        attributes:{
          
        },
        schema: this.schema,
        node: this.node
      });
      this.fieldId = this.alpacaField.id;
      //$(window).bind("resize.app", this.onWinRefresh);      
    },
    className: "kpo-modal-search-linked",
    templateHelpers: function () {
      return {
        fieldId: this.fieldId
      }
    },
    //onDestroy: function () {      
    //  $(window).unbind("resize.app", this.onWinRefresh);
    //},

    onShow: function () {
      //region.currentView.trigger('show');
      this.dialogModel.fetched = false;
      var that = this;
      
      this.dialogModel.ensureFetched().done(_.bind(function () {
        that._unblockActions();
        var tableData = that.dialogModel.get( 'data' );
        var errMsg = that.dialogModel.get( 'errMsg' );

        if( tableData ) {

          that.header = tableData.header;
          var table = $( '#'+ that.fieldId + '_dataTable' );
          table.DataTable( {
            data: tableData.data,
            columns: tableData.header,
            //"pageLength": 3,
            "paging":   false,
            "scrollY":  250,
            "scrollX": true,
            "scrollCollapse": true,
            "drawCallback": function (settings){
                var api = this.api();
            },
            "columnCallback": function( column, data ) {
              console.log(111);
              //if ( $.inArray(data.DT_RowId, selected) !== -1 ) {
                //  $(row).addClass('selected');
              //}
            },
            "rowCallback": function( row, data ) {
              //if ( $.inArray(data.DT_RowId, selected) !== -1 ) {
                //  $(row).addClass('selected');
              //}
            }
          } );
          setTimeout(function(){
            table.DataTable().order( [ 1, 'asc' ] ).draw();
          }, 100 );
         
          var selectedEl = null;
          $( '#'+ that.fieldId + '_dataTable tbody' ).on( 'dblclick', 'tr', function () {
            that.trigger( "dialog:rowDbClick", that.selectedRow );
          } );
          $( '#'+ that.fieldId + '_dataTable tbody' ).on( 'click', 'tr', function () {
            that.selectedRow = $.extend( [],that.header );
            var cells = $( this ).find( 'td' );
            cells.each ( function( i ) {
              var val = $( cells[i] ).html();
              that.selectedRow[i]['value'] = val;
            } );    
            //------- send event
            that.trigger( "dialog:rowClick", that.selectedRow );
            //-------
            if( selectedEl ) {
              $( selectedEl ).removeClass('selected');
            }
            selectedEl = this;
            $( selectedEl ).toggleClass('selected');
          } );
        } else {
          //------- send event
          that.trigger( "dialog:error", errMsg );
          //-------
        }
      }));
    },
    onRender: function () {

    },
    getV2UrlPrefix: function() {
        var updatedData = Url.combine( this.ajaxConnector.connection.url.replace("/api/v1", "/api/v2"));
        return updatedData;
    },

    close: function () {
      this.destroy();
      this.trigger('close');
    },

    _blockActions: function () {
      var loadrFieldID = this.fieldId + '_loader';
       $('#'+loadrFieldID).removeClass('binf-hidden');
    },

    _unblockActions: function () {
      var loadrFieldID = this.fieldId + '_loader';
      $('#'+loadrFieldID).addClass('binf-hidden');
    }
  });

  _.extend(SAPValuesDialogView.prototype, LayoutViewEventsPropagationMixin);

  return SAPValuesDialogView;

});


csui.define('css!pawdattributes/dialogs/saprequestselectdialog/dialog',[],function(){});

csui.define('css!pawdattributes/dialogs/saprequestselectdialog/css/jquery.dataTables',[],function(){});
csui.define('pawdattributes/form/impl/fields/saprequestselect/saprequestselect.editable.behavior',[
    'require',
    'csui/lib/underscore', 
    'csui/lib/jquery', 
    'csui/lib/marionette', 
    'csui/utils/base',
    'csui/utils/url',
    'csui/controls/globalmessage/globalmessage',
    'pawdattributes/dialogs/saprequestselectdialog/dialog.view',
    'css!pawdattributes/dialogs/saprequestselectdialog/dialog',
    'csui/lib/jquery.dataTables/js/jquery.dataTables',
    'css!pawdattributes/dialogs/saprequestselectdialog/css/jquery.dataTables'
], function ( require,
              _, 
              $,
              Marionette, 
              base,
              Url,
              GlobalMessage,
              SAPRequestSelectView
            ) {

  var SAPRequestSelectEditableBehavior = Marionette.Behavior.extend({

    constructor: function SAPRequestSelectEditableBehavior(options, view) {
      Marionette.Behavior.prototype.constructor.apply(this, arguments);
      this.view = view;
      this.view.formView = this.view.options.alpacaField && 
                           this.view.options.alpacaField.connector.config.formView;
      this.ajaxConnector =  this.view.options.alpacaField.connector.config.formView.node.connector;
      this.originatingView = this.view.options.alpacaField.connector.config.formView.options.originatingView;
      this.view.getEditableBehavior = _.bind(function () {
        return this;
      }, this);
      this.SAPRequestSelecDialog = null;
    },

    ui: function () {

      return _.extend({
        editIcon: '.csui-icon-edit.icon-edit'
      }, this.view.ui );
    },

    events: {
      'click @ui.editIcon': 'onEditIconClicked'
    },

    showSearchDialog: function() {
        var self = this;
        csui.require(['csui/controls/dialog/dialog.view'], function(){
            self.dialogButtons = [{
              id: 'select',
              label:'Select',
              disabled: true,
              click: _.bind(self.onSelectButton, self)
            },{
              label: 'Cancel',
              close: true
            }];    
            self.SAPRequestSelecDialog = arguments[0];

            self.SAPRequestSelectView = new SAPRequestSelectView( {
              // options parameters
              context               : self.options.context,
              alpacaField           : self.options.alpacaField,
              schema                : self.options.schema,
              node                  : self.options.node
            } );

            self.SAPRequestSelecDialog = new self.SAPRequestSelecDialog( {
              title: 'SAP data',//options.dialogTitle,
              headerView: null,//this._headerControl,
              view: self.SAPRequestSelectView,
              className: 'kpo-search-linked-documents',//alpaca-control binf-col-sm-9
              attributes: {
                //'aria-label': 'xxxxxxxx',//options.dialogTitle
              },
              largeSize: false,
              buttons: self.dialogButtons
            } );
            //self.listenTo( self.SAPRequestSelectView, 'document:selected', self.onDocumentSelected );
            //self.listenTo( self.SAPRequestSelectView, 'searchState:changed', self.onSearchStateChange);
            self.listenTo( self.SAPRequestSelectView, 'dialog:rowDbClick', self.onValueChange );
            self.listenTo( self.SAPRequestSelectView, 'dialog:rowClick', self.onValueSelect);
            self.listenTo( self.SAPRequestSelectView, 'dialog:error', self.showError);
            self.SAPRequestSelecDialog.show();
        } );
    },
    getValueData: function( rowdata ){
      /*
      [ 
        {"value":0,
         "viewFieldName":"Value change",
         "fieldName":"DIFWR"
        },
        {"value":26852.85,
         "viewFieldName":"Value (USD)",
         "fieldName":"ZZ_NETWR"}
      ]
      */
      var value = null;
      _.forEach( rowdata, function( cell ) {
        if( cell.selected ){
          if( !value ){
            value = [];
          }
          value.push( {
            "value":cell.value,
            "viewFieldName":cell.title,
            "fieldName":cell.fieldName
          } );
        }
      } )
      return value;
    },
    onValueSelect: function ( rowdata ) {      
      var selectButton = this.SAPRequestSelecDialog.footerView.getButtons()[0];
      selectButton.model.set("disabled", false);
      selectButton.$el.prop("disabled", false);      
    },
    onValueChange: function ( rowdata ) {

      var value = this.getValueData( rowdata );
      // set form value
      this.view.options.alpacaField.setValueAndValidate( JSON.stringify( value ) );
      // save form data
      this.view.options.alpacaField.fieldView.setValue( JSON.stringify( value ) );
      
      // refresh view
      var i, strData = "";
      for( i = 0; i < value.length; i++ ) {
        var el = value[ i ];
        if( i > 0 ) { strData += "</br>" };
        strData += "<span style='font-weight: bold;'>" + el.viewFieldName + "</span> : " + el.value;
      }
      var viewFieldID = this.view.options.alpacaField.id + '_value';
      this.field = $('#' + viewFieldID );
      this.field.html(strData);   
      this.SAPRequestSelecDialog.stopListening();
      this.SAPRequestSelecDialog.destroy();        
    },
    showError: function( msg ){
      var errorFieldID = this.view.options.alpacaField.id + '_error';
      $('#'+errorFieldID).html( msg );
    },
    onEditIconClicked: function (e) {
      e.stopImmediatePropagation();
      // Show search dialog
      this.showSearchDialog();        
    },
    onSelectButton: function (e) {    
      var row = this.SAPRequestSelectView.selectedRow;
      this.onValueChange( row );
    },
    getV2UrlPrefix: function() {
      var updatedData = Url.combine( this.ajaxConnector.connection.url.replace("/api/v1", "/api/v2"));
      return updatedData;
    }
  });

  return SAPRequestSelectEditableBehavior;

});


/* START_TEMPLATE */
csui.define('hbs!pawdattributes/form/impl/fields/saprequestselect/saprequestselect',['module','hbs','nuc/lib/handlebars'], function( module, hbs, Handlebars ){ 
var t = Handlebars.template({"1":function(depth0,helpers,partials,data) {
    var stack1;

  return ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isAvailableAttribute : stack1),{"name":"if","hash":{},"fn":this.program(2, data, 0),"inverse":this.noop})) != null ? stack1 : "");
},"2":function(depth0,helpers,partials,data) {
    var helper;

  return "      <div class=\"csui-icon-edit inline-edit-icon icon-edit\" title=\""
    + this.escapeExpression(((helper = (helper = helpers.edit || (depth0 != null ? depth0.edit : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"edit","hash":{}}) : helper)))
    + "\"></div>\r\n";
},"compiler":[6,">= 2.0.0-beta.1"],"main":function(depth0,helpers,partials,data) {
    var stack1, helper;

  return "<div class=\"kpo-sap-request-select-field\">\r\n  <div class=\"cs-field-read\">\r\n    <div class=\"cs-field-read-inner\">\r\n      <div id=\""
    + this.escapeExpression(((helper = (helper = helpers.id || (depth0 != null ? depth0.id : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"id","hash":{}}) : helper)))
    + "_value\" class=\"cs-name\">\r\n      "
    + ((stack1 = ((helper = (helper = helpers.displayValue || (depth0 != null ? depth0.displayValue : depth0)) != null ? helper : helpers.helperMissing),(typeof helper === "function" ? helper.call(depth0,{"name":"displayValue","hash":{}}) : helper))) != null ? stack1 : "")
    + "\r\n      </div>\r\n    </div>\r\n  </div>\r\n  <div class=\"icon-container binf-hidden\" style=\"float:right;\">\r\n"
    + ((stack1 = helpers["if"].call(depth0,((stack1 = (depth0 != null ? depth0.schema : depth0)) != null ? stack1.isVisibleAttribute : stack1),{"name":"if","hash":{},"fn":this.program(1, data, 0),"inverse":this.noop})) != null ? stack1 : "")
    + "  </div>\r\n</div>";
}});
Handlebars.registerPartial('pawdattributes_form_impl_fields_saprequestselect_saprequestselect', t);
return t;
});
/* END_TEMPLATE */
;

csui.define('css!pawdattributes/form/impl/fields/saprequestselect/saprequestselect',[],function(){});
/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('pawdattributes/form/fields/saprequestselect/pawdsaprequestselect.view',[
  'csui/lib/underscore',
  'csui/controls/form/impl/fields/csformfield.view',
  'pawdattributes/form/impl/fields/saprequestselect/saprequestselect.editable.behavior',
	'i18n!csui/controls/form/impl/nls/lang',
  'hbs!pawdattributes/form/impl/fields/saprequestselect/saprequestselect',
  'css!pawdattributes/form/impl/fields/saprequestselect/saprequestselect',
	'csui/lib/binf/js/binf',
	'csui/lib/handlebars.helpers.xif'], function (	
                          _,
                          FormFieldView,
                          SAPRequestSelectEditableBehavior,
													lang, 
													template
												) {
  "use strict";
  
  var PAWDSAPRequestSelectFieldView = FormFieldView.extend({

    constructor: function PAWDSAPRequestSelectFieldView(options) {
      
      // get additional options
      var _schema = options.alpaca.schema;
      this.node = options.alpacaField.connector.config.formView.node;

      this.referenceData = options.model.get("referenceData");
      
      // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
      // Override Base behavior
      // Inside base class occur same call, 
      // but function _.extend of "underscore" 
      // worked as "merge" therefore will implimennted overrided functionality.
      // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
      
      this.behaviors = _.extend({
        FormFieldEditable: {
          // overriden editable behavior class
          behaviorClass         : SAPRequestSelectEditableBehavior,
          // set options for class behavior
          context               : options.context,
          alpacaField           : options.alpacaField,
          schema                : _schema,
          node                  : this.node
        }
      }, this.behaviors);

      FormFieldView.apply(this, arguments);
    },
    ui:{
      dictDisplayName: '.kpo-sap-request-select-field'
    },
    events: {
      'keypress @ui.readField': 'onKeyPressRead',
      'mouseover @ui.dictDisplayName': 'showEditIcon',
      'mouseleave @ui.dictDisplayName': 'hideEditIcon'
    },

    showEditIcon: function () {
      var applyAllIcon = this.$el.find(".icon-container");
      if (applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon[0].classList.remove("binf-hidden");
      }
      return;
    },

    hideEditIcon: function () {
      var applyAllIcon = this.$el.find(".icon-container");
      if (!applyAllIcon.hasClass('binf-hidden')) {
        applyAllIcon.addClass('binf-hidden');
      }
      return;
    },

    getDisplayValue: function () {
      return this.getEditValue();
    },

    className: 'cs-formfield cs-textfield',

    template: template,

    templateHelpers: function () {
      var multiFieldLabel        = "",
          data                   = lang.noValue,
          readModeAria           = "", // better default value?
          readModeMultiFieldAria = "", // better default value?
          isRequired             = false,
          isReadOnly             = this.mode === "readonly",
          requiredTxt            = "",
          maxLength = this.options.alpacaField && this.options.alpacaField.schema && this.options.alpacaField.schema.maxLength;

      isRequired = this.options.alpacaField && this.options.alpacaField.isRequired();
      requiredTxt = isRequired ? lang.requiredField : "";

      if (!!this.model.get('data')) {
        data = this.model.get('data');
      }
      if (this.alpacaField && this.alpacaField.options &&
          this.alpacaField.options.isMultiFieldItem) {
        multiFieldLabel = (this.alpacaField.parent && this.alpacaField.parent.options) ?
                          this.alpacaField.parent.options.label : "";
      }
      if (this.model.get('options')) {
        readModeAria = isReadOnly ?
                       _.str.sformat(lang.fieldReadOnlyAria, this.model.get('options').label,
                           data) + requiredTxt :
                       _.str.sformat(lang.fieldEditAria, this.model.get('options').label, data) +
                       requiredTxt;
      }

      readModeMultiFieldAria = isReadOnly ?
                               _.str.sformat(lang.fieldReadOnlyAria, multiFieldLabel, data) +
                               requiredTxt :
                               _.str.sformat(lang.fieldEditAria, multiFieldLabel, data) +
                               requiredTxt;

      return _.extend(FormFieldView.prototype.templateHelpers.apply(this), {
        inputType: 'text',
        displayValue: data,
        idBtnLabel: this.options.labelId,
        idBtnDescription: this.options.descriptionId,
        readModeAria: readModeAria,
        readModeMultiFieldAria: readModeMultiFieldAria,
        multiFieldLabel: multiFieldLabel,
        ariaRequired: isRequired,
        maxLength: maxLength
      });
    },
    onShow:function(){
    	
    },
    onKeyPressRead: function (event) {

    },

    setStateWrite: function (validate, focus, prevState) {
      return true; // we did all
    },

    allowEditOnEnter: function () {
      var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      return true;
    },

    allowEditOnClickReadArea: function () {
	    var schema = this.model.get("schema");
      if( !schema.isAvailableAttribute ) {
    	  return false;
      }
      return true;
    },

    getEditValue: function () {
      var val = this.ui.writeField.val();
      return val;
    }
  } );

  return PAWDSAPRequestSelectFieldView;
});

csui.define('pawdattributes/form/fields/saprequestselect/alpcsuipawdsaprequestselectfield',[
	'csui/lib/underscore', 
	'csui/lib/jquery', 
	'csui/lib/backbone',
	'csui/lib/marionette', 
	'csui/lib/alpaca/js/alpaca',
  'pawdattributes/form/fields/saprequestselect/pawdsaprequestselect.view',
  'pawdattributes/utils/contexts/factories/saptabledata'
], function (
      _, 
      $, 
      Backbone, 
      Marionette, 
      Alpaca,
      SAPFieldView, 
      SapDataModelFactory ) {

  Alpaca.Fields.CsuiPAWDSAPRequestSelectField = Alpaca.Fields.TextField.extend({

    constructor: function CsuiPAWDSAPRequestSelectField(container, data, options, schema, view, connector,
        onError) {
      this.base(container, data, options, schema, view, connector, onError);
    },

    getFieldType: function () {
      return 'text';
    },

    postRender: function (callback) {
      this.base(callback);
      // There we check assigned value and do request if true.
      // Example this.data = '[{"value":"CO2","viewFieldName":"External Change Number of Version","fieldName":"EXTNR"},{"value":-420000,"viewFieldName":"Value change","fieldName":"DIFWR"},{"value":-1237.22,"viewFieldName":"Value (USD)","fieldName":"ZZ_NETWR"}]';
      // this.data = '[{"value":"CO2","viewFieldName":"External Change Number of Version","fieldName":"EXTNR"},{"value":-420000,"viewFieldName":"Value change","fieldName":"DIFWR"},{"value":-1237.22,"viewFieldName":"Value (USD)","fieldName":"ZZ_NETWR"}]';
      this.showField();
      this.field.parent().addClass("csui-field-" + this.getFieldType());
      if( !this.schema.isVisibleAttribute ) {
        this.field.attr( "hidden", true );
      }
    },

    showField: function () {
      var id = this.id;
      var id4Label, 
          id4Description = this.options ? this.options.descriptionId : '',
          labelElement   = $(this.field[0]).find('label');

      if ( labelElement && labelElement.length == 1 ) {
        id4Label = labelElement.attr('for') + "Label";
        labelElement.attr('id', id4Label);
      }
      
      if( this.data && this.data != null ) {
        // Convert data to view 
        var i, strData = "", dataObj = JSON.parse( this.data );

        for( i = 0; i < dataObj.length; i++ ) {
          var el = dataObj[ i ];
          if( i > 0 ) { strData += "</br>" };
          strData += "<span style='font-weight: bold;'>" + el.viewFieldName + "</span> : " + el.value;
        }
        this.data = strData;
      }
      
      this.fieldView = new SAPFieldView({
        context: this.connector.config.context,
        model: new Backbone.Model({
          data: this.data,
          options: this.options,
          schema: this.schema,
          inputType: 'text',
          id: id // <input type=text
        }),
        id: _.uniqueId(id), // wrapper <div>
        alpacaField: this,
        labelId: id4Label,
        descriptionId: id4Description,
        value: this.data,
        readonly: true,
        dataId: this.name,
        path: this.path, 
        alpaca: {
          data: this.data,
          options: this.options,
          schema: this.schema
        }
      });
      var $field = $('<div>').addClass('alpaca-control');
      this.getControlEl().replaceWith($field);
      this.region = new Marionette.Region({el: $field});
      this.region.show(this.fieldView);
	
      return;
    },

    setValueAndValidate: function (value, validate) {
      this.setValue(value);
      var bIsValid = true;
      if (validate) {
        bIsValid = this.validate();
        this.refreshValidationState(false);
      }
      return bIsValid;
    },

    focus: function () {
      this.fieldView.setFocus();
    },

    destroy: function () {
      this.base();
      if (this.region) {
        this.region.destroy();
      }
    }
  });

  Alpaca.registerFieldClass( 'pawdsapselectrequest', Alpaca.Fields.CsuiPAWDSAPRequestSelectField, 'bootstrap-csui');
  Alpaca.registerFieldClass( 'pawdsapselectrequest', Alpaca.Fields.CsuiPAWDSAPRequestSelectField, 'bootstrap-edit-horizontal');

  return $.alpaca.Fields.CsuiPAWDSAPRequestSelectField;
});

csui.define('bundles/pawdattributes-all',[
     // add public files for this module here
	 "pawdattributes/form/fields/pawdintfield/alpcsuipawdintfield",
	 "pawdattributes/form/fields/pawdtxtfield/alpcsuipawdtxtfield",
	 "pawdattributes/form/fields/pawdnickname/alpcsuipawdnicknamefield",
	 "pawdattributes/form/fields/common/popupsqlpicker/alpcsuicommonpopupsqlfield",
	 "pawdattributes/form/fields/securitytemplatefield/alpcsuisecuritytemplatefield",
	 "pawdattributes/form/fields/pawdtextareafield/alpcsuipawdtextareafield",
	 "pawdattributes/form/fields/pawdbooleanfield/alpcsuipawdbooleanfield",
	 "pawdattributes/form/fields/datetimefield/alpcsuipawddatetimefield",
	 "pawdattributes/form/fields/usergroupfield/alpscuiusergroupfield",
	 "pawdattributes/form/fields/usergroupfield/alpscuiuserofgroupfield",
	 "pawdattributes/form/fields/pawdtxtpopup/alpcsuipawdselectfield",
	 "pawdattributes/form/fields/pawddocnumberfield/alpcsuipawddocnumberfield",
	 "pawdattributes/form/fields/pawdclassificationpath/alpcsuipawdclassificationpathfield",
	 "pawdattributes/form/fields/pawdsystemname/alpcsuipawdsystemnamefield",	 
	 "pawdattributes/form/fields/documentlinkinteger/alpcsuipawddocumentlinkintegerfield",	 
	 "pawdattributes/form/fields/pawdstringsqlpopup/alpcsuipawdsqlpopupfield",
	 "pawdattributes/form/fields/saprequest/alpcsuipawdsaprequestfield",
	 "pawdattributes/form/fields/saprequestselect/alpcsuipawdsaprequestselectfield"
], {});

csui.require([
  'require',
  'css'
], function (require, css) {
  // Load the bundle-specific stylesheet
  css.styleLoad(require, 'pawdattributes/bundles/pawdattributes-all');
});
