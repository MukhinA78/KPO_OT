import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ModifyDictionaryComponent } from './modify-dictionary.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: ModifyDictionaryComponent;
  let fixture: ComponentFixture<ModifyDictionaryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ModifyDictionaryComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(ModifyDictionaryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
