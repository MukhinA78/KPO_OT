import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CascadeMainDictionaryField } from './cascade-main-dictionary-field.component';

describe('DictionaryRefFieldComponent', () => {
  let component: CascadeMainDictionaryField;
  let fixture: ComponentFixture<CascadeMainDictionaryField>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [CascadeMainDictionaryField]
    })
    .compileComponents();

    fixture = TestBed.createComponent(CascadeMainDictionaryField);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    
    expect(component).toBeTruthy();
  });
});
