unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.ToolWin;

type
  TForm1 = class(TForm)
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    ToolButton7: TToolButton;
    ToolButton8: TToolButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ToolButton3Click(Sender: TObject);
    procedure ToolButton2Click(Sender: TObject);
    procedure ToolButton1Click(Sender: TObject);
    procedure ToolButton4Click(Sender: TObject);
    procedure ToolButton5Click(Sender: TObject);
    procedure ToolButton6Click(Sender: TObject);
    procedure ToolButton7Click(Sender: TObject);
    procedure ToolButton8Click(Sender: TObject);

  private
    { Déclarations privées }

  end;

var
  Form1: TForm1;

implementation

uses DynamicPaintBox, DynamicShapes;

{$R *.dfm}

var
  FDynamicPaintBox: TDynamicPaintBox;

procedure TForm1.FormCreate(Sender: TObject);
begin
  // Crée un TDynamicPaintBox sur tout le client du formulaire.
  FDynamicPaintBox := TDynamicPaintBox.Create(Self);
  FDynamicPaintBox.Parent := Self;
  FDynamicPaintBox.Align := alClient;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FDynamicPaintBox.Free;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // Si l'utilisateur appuie sur la touche Suppr, supprime la forme sélectionnée.
  if Key = VK_DELETE then
  begin
    FDynamicPaintBox.RemoveSelectedShape;
    // Annule la propagation de l'événement.
    Key := 0;
  end;
end;

procedure TForm1.ToolButton1Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stRectangle, 120, 90);
end;

procedure TForm1.ToolButton2Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stEllipse, 100, 100);
end;

procedure TForm1.ToolButton3Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stPolygon, 140, 100);
end;

procedure TForm1.ToolButton4Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stRoundedRectangle, 120, 90);
end;

procedure TForm1.ToolButton5Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stDiamond, 120, 90);
end;

procedure TForm1.ToolButton6Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stStar, 120, 90);
end;

procedure TForm1.ToolButton7Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stHexagon, 120, 90);
end;

procedure TForm1.ToolButton8Click(Sender: TObject);
begin
  FDynamicPaintBox.AddShape(stPentagon, 120, 90);
end;

end.
