import { Component, Input, Output, EventEmitter } from '@angular/core';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { MatSelectModule } from '@angular/material/select';
import { NgStyle, CommonModule } from "@angular/common";
import { MatInputModule } from '@angular/material/input';
import { FormsModule } from '@angular/forms';
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatIconModule } from '@angular/material/icon';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;

@Component({
  selector: 'app-cascade-main-dictionary-field',
  imports: [
    MatFormFieldModule, 
    FormsModule,
    MatIconModule,
    MatInputModule, 
    NgStyle, 
    CommonModule,
    MatTableModule,
    MatSelectModule],
  templateUrl: './cascade-main-dictionary-field.component.html',
  styleUrl: './cascade-main-dictionary-field.component.css'
})
export class CascadeMainDictionaryField {

  @Input() model: any = null;
  @Input() dictionaryID: number;
  @Input() dictionaryName: string;
  @Input() label: string;

  dataSource:any;
  filtersIsShowed:boolean = false;
  primaryAttrs:any[]=[];
  secondaryAttrs:any[]=[];
  localesDataDysplayedType:string ="none";
  displayedFiltersColumns: string[] = ['SecondaryDictName', 'SecondaryAttribute', 'Condition', 'PrimariDictName', 'PrimaryAttribute', 'AndOr', 'Delete'];

  constructor(
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
  }
  
  ngAfterViewInit() {
    this.modalMeessageService.process();
    return Promise.all([
      this.controllerService.getDictionaryAttrs(this.model.ID), 
      this.controllerService.getDictionaryAttrs(this.dictionaryID)])
    .then(attrs => {

      this.modalMeessageService.close();
      this.primaryAttrs = attrs[0].data;
      this.secondaryAttrs = attrs[1].data;
      return;
    })
    .catch(err=>{
      this.modalMeessageService.close();
      this.modalMeessageService.error(err.message);
    })
  }

  colapse() {

    this.hideFiltersData();
  }

  addFilter() {
    this.model.filters.push({
      "ID": null,
      "SecondaryDictID": this.dictionaryID,
      "SecondaryDictName": this.dictionaryName,
      "SecondaryAttributeID": null,
      "Condition": null,
      "PrimaryDictID": this.model.ID,
      "PrimariDictName": this.model.DictName,
      "PrimaryAttributeID": null,
      "AndOr": null,
      "Order": this.model.filters.length + 1
    });
    
    this.dataSource = new MatTableDataSource<any>(this.model.filters);
    this.filtersIsShowed = true;
    this.localesDataDysplayedType = "block";
  }

  deleteFiter(index:number) {
    
    this.model.filters.splice(index, 1);
    this.dataSource = new MatTableDataSource<any>(this.model.filters);
  }

  showFiltersData() {
    
    if (this.filtersIsShowed) {
      this.hideFiltersData();
      return;
    }
    
    this.dataSource = new MatTableDataSource<any>(this.model.filters);
    this.filtersIsShowed = true;
    this.localesDataDysplayedType = "block";
  }

  hideFiltersData() {

    this.localesDataDysplayedType = "none";
    this.filtersIsShowed = false;
  }

  showHideLocalesData() {

    return {
      height:"auto",
      overflow:"hide",
      "overflow-y":"hide",
      display:this.localesDataDysplayedType,
      "padding-left": "30px"
    }
  }
}