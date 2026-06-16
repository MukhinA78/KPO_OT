import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ModifyDictionaryRecordComponent } from './modify-dictionary-record.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: ModifyDictionaryRecordComponent;
  let fixture: ComponentFixture<ModifyDictionaryRecordComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ModifyDictionaryRecordComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(ModifyDictionaryRecordComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
