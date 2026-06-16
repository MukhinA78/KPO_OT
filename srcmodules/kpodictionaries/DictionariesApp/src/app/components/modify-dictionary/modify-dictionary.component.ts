/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatTooltipModule } from '@angular/material/tooltip';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import {MatSelectModule} from '@angular/material/select';
import { MAT_FORM_FIELD_DEFAULT_OPTIONS, MatFormFieldModule } from "@angular/material/form-field";
import {CdkDrag, CdkDragHandle} from '@angular/cdk/drag-drop';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';
import { MultilingualTextField } from '../multilingual-text-field/multilingual-text-field.component';
import { ModifyDictionaryAttributeDialog } from '../modify-dictionary-attribute-dialog/modify-dictionary-attribute-dialog.component';

declare var $: any;
//import * as _ from 'lodash';

interface DictionaryTypes {
  id: number;
  text: string;
}

@Component({
  selector: 'app-modify-dictionary',
  imports: [
    MatFormFieldModule,
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatTableModule,
    MultilingualTextField,
    MatSelectModule, ModifyDictionaryAttributeDialog, CdkDrag, CdkDragHandle, MatTooltipModule],
  providers: [{
    provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
    useValue: { subscriptSizing: 'dynamic' },
  }],
  templateUrl: './modify-dictionary.component.html',
  styleUrl: './modify-dictionary.component.css'
})

export class ModifyDictionaryComponent {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;
  @Input() locales: any = null;
  @Input() locale: string = "";
  @Input() record: any = null;
  @Input() columns: any = null;
  @Input() columnsDef: any = null;
  @Input() pk: any = null;

  dictionatyTypes: DictionaryTypes[] = [
      {id:0, text:"Users"},
      {id:1, text:"Systems"}
  ];

  columnsDataSource:any = new MatTableDataSource<any>();
  attrsDisplayedColumns: any[] = [];

  @ViewChild('modifyDictionaryAttributeDialog') modifyDictionaryAttributeDialog: ModifyDictionaryAttributeDialog;

  dictStructure:any = {};
  dictOldStructure:any = {};
  workFinished: boolean = false;
  public dataChanged: boolean = false;
  attrsSelection = new SelectionModel<any>(false, []);
  type: string = "new";
  rec: any = {}; 

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();
  
  open(title:string, type:string): Promise<boolean> {

    if (type == "new") {
      
      this.dictionary = {
        "id": null,
        "dysplay_name": "",
        "table_name": "",
        "type": 0,
        "description": "",
        "hovered": false
      }
      this.title = `${title}`;
    } else {

      this.title = `${title}: ${this.dictionary.dysplay_name}`;
    }

    this.type = type;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;

    return this.init()
    .finally(() => {
      this.modalMeessageService.close();
      return new Promise((resolve, reject) => {

        var interval = setInterval(() => {
          if (this.workFinished == true) {

            clearInterval(interval);
            return resolve(this.dataChanged);
          }
        }, 100);
      });
    })
  }

  changeDictType(val:any) {

    for( let l of this.locales) {
      
      this.dictStructure.HeaderData[l].DictType = val;
    }
  }

  addAttribute() {

    let attrTmpl:any = {
      "AttrType": "String",
      "ID": null,
      "DictId": this.dictionary.id,
      "InternalAttrName": "",
      "InternalDataType": "String",
      "DisplayOrder": 1,
      "IsRequired": 0,
      "IsFiltering": 1,
      "IsShowInTable": 1,
      "IsShowInChoice": 1,
      "IsShowInAttribute": 1,
      "AttrDisplayType": 0,
      "AttrValuesDivider": "",
      "IsOrdering": 1,
      "IsAPrimaryKey": 0,
      "refDictId": null,
      "refSubtypeId": null,
      "IsShowInFacet": 0,
      "SortOrder": 1,
      "DateFormat": null,
      "refRootObj": null,
      "UUID": crypto.randomUUID(),
      "hovered": false
    }
    for (let loc of this.locales) {

      attrTmpl[`AttrName_${loc}`] = "";
    }
    this.modifyDictionaryAttributeDialog.open(
      `Add New Attribute`, 
      structuredClone(attrTmpl), "new") 
    .then((data:any) => {

      if (!this.areObjectsEqual(data, attrTmpl)) {

        this.dictStructure.CurrentDictionaryAttrs.unshift(data);
        this.columnsDataSource = new MatTableDataSource<Element>(this.dictStructure.CurrentDictionaryAttrs);
      }
    })
  }

  areObjectsEqual(obj1:any, obj2:any) {

    // Check if both are objects and not null
    if (typeof obj1 !== 'object' || obj1 === null || typeof obj2 !== 'object' || obj2 === null) {
      return obj1 === obj2; // Compare primitives or check for reference equality on non-object types
    }

    // Get the keys of the objects
    const keys1 = Object.keys(obj1);
    const keys2 = Object.keys(obj2);

    // Check if the number of keys is the same
    if (keys1.length !== keys2.length) {
      return false;
    }

    // Iterate through keys and recursively compare values
    for (const key of keys1) {
      if (!keys2.includes(key) || !this.areObjectsEqual(obj1[key], obj2[key])) {
        return false;
      }
    }

    return true;
  }

  editAttribute() {

    if (this.attrsSelection.isEmpty()) {

      this.modalMeessageService.info("Attribute is't selected.");
      return;
    }

    if (this.attrsSelection.selected[0].IsAPrimaryKey) {

      this.modalMeessageService.info("Primary Key cannot be edited.");
      return;
    }
    
    this.modifyDictionaryAttributeDialog.open(
      `Edit Attribute: ${this.attrsSelection.selected[0][`AttrName_${this.locale}`]}`, 
      this.attrsSelection.selected[0], "edit")
    .then((data:any) => {
      
    })
  }

  deleteAttribute() {

    if (this.attrsSelection.isEmpty()){

      this.modalMeessageService.info("Record isn't selected.");
      return;
    }
    this.modalMeessageService.confirm("A You Sure? Delete Selected Record?")
    .then(ok=>{

      if (ok) {

        let i = 0;
        for (i=0; i<this.dictStructure.CurrentDictionaryAttrs.length; i++) {

          if (this.dictStructure.CurrentDictionaryAttrs[i]["UUID"] == this.attrsSelection.selected[0].UUID) {

            this.dictStructure.CurrentDictionaryAttrs.splice(i, 1);
            this.columnsDataSource = new MatTableDataSource<Element>(this.dictStructure.CurrentDictionaryAttrs);
            break;
          }
        }
      }
    })
  }

  transformFoSave(tO:any) {
    
    let i:number = 0;
    for ( i=0; i < tO.CurrentDictionaryAttrs.length; i++) {

      tO.CurrentDictionaryAttrs[i]["AttributeID"] = tO.CurrentDictionaryAttrs[i].ID;
      delete tO.CurrentDictionaryAttrs[i].ID;
      for (let loc of this.locales) {

        tO.CurrentDictionaryAttrs[i][`AttrName${loc}`] = tO.CurrentDictionaryAttrs[i][`AttrName_${loc}`];
        delete tO.CurrentDictionaryAttrs[i][`AttrName_${loc}`];
      }
    }
    let dataForSave:any = {
      DictTableName:"",
      DictType:'0',
      AttrsData: tO.CurrentDictionaryAttrs
    };
    for (let loc of this.locales) {
      if (tO.HeaderData[loc].DictDescr) {

        dataForSave[`DictDescription${loc}`] = tO.HeaderData[loc].DictDescr;
      }
      if (tO.HeaderData[loc].DictName) {
        
        dataForSave[`DictName${loc}`] = tO.HeaderData[loc].DictName;
      }
      if (tO.HeaderData[loc].TableName) {

        dataForSave["DictTableName"] = tO.HeaderData[loc].TableName;
      }
      if (tO.HeaderData[loc].DictType) {

        dataForSave["DictType"] = tO.HeaderData[loc].DictType;
      }
    }

    return dataForSave;
  }
  
  save() {
    
    for (let loc of this.locales) {

      if (this.dictStructure.HeaderData[`${loc}`].DictName == "") {

        this.modalMeessageService.info(`Field [Dictionary Name] is required.`);
        return;
      }
    }

    if (this.dictStructure.HeaderData["_en_US"].TableName == "") {

      this.modalMeessageService.info(`Field [Table Name] is required.`);
      return;
    }

    if (this.dictStructure.CurrentDictionaryAttrs.length == 0) {

      this.modalMeessageService.info(`The attribute list cannot be empty.`);
      return;
    }
    
    this.modalMeessageService.process();
    return this.save2()
    .then((res:any) => {

      this.modalMeessageService.close();
      if (!res.ok) {

        throw new Error(res.errMsg);
      }
       this.modalMeessageService.info("Data successfully saved.");
    })
    .catch((err:any) => {
      
      this.modalMeessageService.close();
      this.modalMeessageService.error(err.message);
    });
  }

  save2() {
    
    if (this.type=="modify") {
      return this.controllerService.updateDictionaryStructure(this.dictionary.id, this.transformFoSave(structuredClone(this.dictStructure)), this.transformFoSave(structuredClone(this.dictOldStructure)));
    }
    return this.controllerService.saveDictionaryStructure([this.transformFoSave(structuredClone(this.dictStructure))]);
  }
  
  init() {
    
    if (this.type == "modify") {

      this.modalMeessageService.process();
      return this.controllerService.getDictionaryStructure(this.dictionary.id)
      .then((res:any) => {

        this.modalMeessageService.close();
        if (!res.ok) {

          throw new Error(res.errMsg);
        }
        
        this.dictStructure = res.data;
        for (let x of this.dictStructure.CurrentDictionaryAttrs) {
          x["UUID"] = crypto.randomUUID();
        }
        this.dictOldStructure = structuredClone(this.dictStructure);

        this.columnsDataSource = this.dictStructure.CurrentDictionaryAttrs;
        this.attrsDisplayedColumns = ["ID", "IsAPrimaryKey", `AttrName_${this.locale}`, "AttrType", "DisplayOrder", "IsRequired"];
        
        return Promise.resolve(true);
      })
      .catch((err:any) => {
        
        this.modalMeessageService.close();
        this.modalMeessageService.error(err.message);
      });
    } else {
      this.dictStructure = {
        "CurrentDictionaryAttrs": [],
        "HeaderData": {
          "_en_US": {
            "DictDescr": "",
            "DictName": "",
            "DictType": 0,
            "languageCode": "_en_US",
            "pK": "",
            "TableName": ""
          },
          "_ru_RU": {
            "DictDescr": "",
            "DictName": "",
            "DictType": 0,
            "languageCode": "_ru_RU",
            "pK": "",
            "TableName": ""
          }
        },
        "Type": {
          "currentPK": "",
          "dictId": null,
          "errMsg": "",
          "OK": true,
          "PK": [
            ""
          ],
          "refDictId": "",
          "type": "simple"
        }
      }

      for (let loc of this.locales) {
        this.dictStructure.HeaderData[loc] = {
          "DictDescr": "",
          "DictName": "",
          "DictType": 0,
          "languageCode": loc,
          "pK": "",
          "TableName": ""
        };
      }

      this.dictOldStructure = structuredClone(this.dictStructure);
      this.columnsDataSource = this.dictStructure.CurrentDictionaryAttrs;
      this.attrsDisplayedColumns = ["ID", "IsAPrimaryKey", `AttrName_${this.locale}`, "AttrType", "DisplayOrder", "IsRequired"];
      
      return Promise.resolve(true);
    }
  }

  close() {
    this.attrsSelection.clear();
    this.workFinished = true
    this.isOpen = false;
  }
}
