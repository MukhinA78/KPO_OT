import { Component, Input, Output, EventEmitter } from '@angular/core';
import { NgStyle, CommonModule } from "@angular/common";
import { MatInputModule } from '@angular/material/input';
import { FormsModule } from '@angular/forms';
import { MAT_FORM_FIELD_DEFAULT_OPTIONS, MatFormFieldModule } from "@angular/material/form-field";
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';

import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;

@Component({
  selector: 'app-user-group-field',
  imports: [
    MatFormFieldModule, 
    FormsModule,
    MatIconModule,
    MatInputModule, 
    NgStyle, 
    CommonModule, 
    MatTableModule,
    MatProgressSpinnerModule],
  providers: [{
    provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
    useValue: { subscriptSizing: 'dynamic' },
  }],
  templateUrl: './user-group-field.component.html',
  styleUrl: './user-group-field.component.css'
})
export class UseGroupFieldComponent {

  @Input() model: any = {};
  @Output()modelChange = new EventEmitter<any>();

  reftableIsShowed:boolean = false;
  filterValue:string = "";
  limitOnPage:number = 5;
  page:number = 0;
  totalCount: number = 0;
  userDataSource:any = new MatTableDataSource<any>();
  selectedfiltersData: any[] = [];
  resourcesLoaded:boolean = false;
  selection = new SelectionModel<any>(false, []);
  selectedDictionaryDisplayedColumns: any[] = [];
  selectedPk:any; // Primary key таблицы выбранного справочника
  usersDataColumns: any[] = [{"dataIndex":"name_formatted", "text":"Full Name", "fVal":""}, {"dataIndex":"name", "text":"Name", "fVal":""}, {"dataIndex":"type", "text":"Type", "fVal":""}];
  usersDisplayedColumns: any[] = ["type", "name_formatted", "name"];

  refContentDysplayedType:string = "none";
  constructor( public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }
  ngAfterViewInit(): void {

    this.userDataSource = new MatTableDataSource<any>();
  }

  applyFilter(event:any) {

    this.resourcesLoaded = true;
    this.filterValue = event.target.value;
    return this.controllerService.getUsers(this.filterValue)
      .then((res:any) => {
        this.resourcesLoaded = false;
        this.userDataSource.data = res.data.data;
        this.totalCount = res.data.total_count;
        this.page = res.data.page - 1;
      })
      .catch((err:any) => {
       this.modalMeessageService.error(err.message);
      });
  }

  colapse() {

    this.hideRefTable();
  }

  clearFilter(key:any, column:any) {

    this.filterValue = "";
    //this.filtersApply();
  }

  clearField() {

    this.model.value = null;
    this.model.displayValue = null;
  }

  selectUserGroup() {
    
    this.model.value = this.selection.selected[0].id;
    this.model.displayValue = this.selection.selected[0].name_formatted;
    this.hideRefTable();
  }

  showRefTable() {
    if ( this.reftableIsShowed) {
      this.hideRefTable();
      return;
    }
    this.modalMeessageService.process();
    
    return this.controllerService.getUsers(this.filterValue, this.page + 1, this.limitOnPage)
    .then((data:any) => {

      if (this.totalCount !== data.data.total_count) {
        this.totalCount = data.data.total_count;
        this.page = 0;
      }
      
      this.userDataSource.data = data.data.data;
      this.refContentDysplayedType = "block";
      this.modalMeessageService.close();
      this.reftableIsShowed = true;
    })
    .catch((err:any) => {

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

  refTableContent() {

    return {
      height:"230px",
      overflow:"hide",
      "overflow-y":"auto",
      display:this.refContentDysplayedType,
      border: "1px solid lightgray"
    }
  }

  filterchanged(event:any, column:any) {

    let key = `ReferenceTableFieldPrefix_${this.model.refDictId}_${column.dataIndex}`;
    this.filterValue = event.target.value;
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