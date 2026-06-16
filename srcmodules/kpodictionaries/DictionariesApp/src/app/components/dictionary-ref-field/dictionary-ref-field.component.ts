import { Component, Input, Output, EventEmitter } from '@angular/core';
import { NgStyle, CommonModule } from "@angular/common";
import { MatInputModule } from '@angular/material/input';
import { FormsModule } from '@angular/forms';
import { MAT_FORM_FIELD_DEFAULT_OPTIONS, MatFormFieldModule } from "@angular/material/form-field";
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';
import { MatIconModule } from '@angular/material/icon';
import { MatTooltipModule } from '@angular/material/tooltip';

import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;

@Component({
  selector: 'app-dictionary-ref-field',
  imports: [
    MatFormFieldModule, 
    FormsModule,
    MatIconModule,
    MatInputModule, 
    NgStyle, 
    CommonModule, 
    MatTableModule, MatTooltipModule],
  providers: [{
    provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
    useValue: { subscriptSizing: 'dynamic' },
  }],
  templateUrl: './dictionary-ref-field.component.html',
  styleUrl: './dictionary-ref-field.component.css'
})
export class DictionaryRefFieldComponent {

  @Input() model: any = {};
  @Output()modelChange = new EventEmitter<any>();

  reftableIsShowed:boolean = false;
  filters:any = {};
  limitOnPage:number = 5;
  page:number = 0;
  totalCount: number = 0;
  selectedDataSource:any = new MatTableDataSource<any>();
  selectedfiltersData: any[] = [];
  selectedDictionaryColumns: any[] = [];
  dictionarySelection = new SelectionModel<any>(false, []);
  selectedDictionaryDisplayedColumns: any[] = [];
  selectedPk:any; // Primary key таблицы выбранного справочника
  selectedColumnsDefinition:any; // Данные столбцов выбранного справочника

  refContentDysplayedType:string = "none";
  constructor( public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }
  ngAfterViewInit(): void {

    this.selectedDataSource = new MatTableDataSource<any>();
  }

  filtersApply() {
    
    this.showRefTable();
  }

  colapse() {

    this.hideRefTable();
  }

  clearFilter(key:any, column:any) {

    column.fVal = null;
    $("#" + key).val('');
    delete this.filters[key];
    
    this.filtersApply();
  }

  clearField() {

    this.model.value = null;
    this.model.displayValue = null;
  }

  selectRecordOfDictionary(): any {

    this.model.value = this.dictionarySelection.selected[0][this.selectedPk];
    this.controllerService.getRecordDisplayValue(this.model.refDictId, this.model.value, this.model)
    .then((res:any)=>{
      this.hideRefTable();
    })
  }

  showHideRefTable() {

    if ( this.reftableIsShowed) {
      this.hideRefTable();
      return;
    }

    this.showRefTable();
  }

  showRefTable() {

    this.modalMeessageService.process();
    let filtersList = Object.values(this.filters);
    
    return Promise.all([this.controllerService.getDictionaryData(this.model.refDictId, this.page + 1, this.limitOnPage, filtersList), this.controllerService.getDictionaryColumns(this.model.refDictId)])
    .then(([dictionaryData, columnsData]) => {

      if (!columnsData.ok) {

        throw new Error(columnsData.errMsg);
      }

      this.selectedColumnsDefinition = columnsData.data;

      if (this.totalCount !== dictionaryData.data.totalCount) {
        this.totalCount = dictionaryData.data.totalCount;
        this.page = 0;
      }
      
      this.selectedDataSource.data = dictionaryData.data.DicrionaryGridData;
      this.selectedDictionaryColumns = dictionaryData.data.columnData;
      this.selectedfiltersData = dictionaryData.data.filtersData;
      this.selectedPk = dictionaryData.data.currentPrimaryKey;
      for (let c of this.selectedDictionaryColumns) {
        c['filtrable'] = false;
        for (let f of this.selectedfiltersData) {
          if (f.text == c.text) {
            c.filtrable = true;
          }
        }
      }

      this.selectedDictionaryDisplayedColumns = this.selectedDictionaryColumns.map((col:any) => col.dataIndex);//["Attr_RecordID", "Attr_RemarksGroupNum", "Attr_RemarksGroupDescription"]
      this.refContentDysplayedType = "block";
      this.modalMeessageService.close();
      this.reftableIsShowed = true;
    })
    .catch(err => {

      this.modalMeessageService.close();
      this.modalMeessageService.error(err)
    })

  }

  hideRefTable() {

    this.refContentDysplayedType = "none";
    this.reftableIsShowed = false;
  }

  refTableStyle() {

    return {
      overflow:"hide",
      "overflow-y":"auto",
      display:this.refContentDysplayedType,
      "padding-left": "30px"
    }
  }

  filterchanged(event:any, column:any) {

    let key = `ReferenceTableFieldPrefix_${this.model.refDictId}_${column.dataIndex}`;
    this.filters[key] = {xtype:'text', name: key, value:event.target.value};
  }

  toString(obj:any) {
    return JSON.stringify(obj)
  }
}

export interface Dictionary {
    id:number;
    dysplay_name: string;
    table_name: string;
    description: string;
    type: number;
}

export interface Filter {
    xtype:number;
    name: string;
    value: string;
}