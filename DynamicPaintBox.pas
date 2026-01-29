unit DynamicPaintBox;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Graphics, Vcl.ExtCtrls,
  Vcl.Forms, System.Generics.Collections, Windows, DynamicShapes;

type
  // TDynamicPaintBox est un composant descendant de TPaintBox qui gère
  // une liste de formes dynamiques (instances de TDynamicShape) et leurs interactions
  // (sélection, déplacement, redimensionnement). Il offre également la possibilité
  // de créer et d'ajouter automatiquement une nouvelle forme centrée.
  TDynamicPaintBox = class(TPaintBox)
  private
    // Liste des formes à dessiner
    FShapes: TList<TDynamicShape>;
    // Forme actuellement sélectionnée (pour déplacement/redimensionnement)
    FCurrentShape: TDynamicShape;
    // Calcule la position pour centrer une forme de dimensions données dans le client
    function GetCenterPosition(const ShapeWidth, ShapeHeight: Integer): TPoint;
    // Gestionnaire de l'événement MouseDown pour la sélection et le démarrage du déplacement
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    // Gestionnaire de l'événement MouseMove pour mettre à jour le déplacement/redimensionnement
    procedure PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    // Gestionnaire de l'événement MouseUp pour terminer le déplacement/redimensionnement
    procedure PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    // Invalide une région spécifique du composant (en fonction de la position du parent)
    procedure RepaintRegion(const ARect: TRect);
  public
    // Constructeur du composant, qui initialise la liste de formes et les événements souris.
    constructor Create(AOwner: TComponent); override;
    // Destructeur pour libérer les ressources.
    destructor Destroy; override;
    // Surcharge 1 : Ajoute une forme déjà créée, puis invalide le composant pour redessiner
    procedure AddShape(AShape: TDynamicShape); overload;
    // Surcharge 2 : Crée une forme (centrée dans le composant) via la méthode factory et l'ajoute
    procedure AddShape(AType: TShapeType; AWidth, AHeight: Integer); overload;
    // Supprime toutes les formes de la liste et invalide le composant
    procedure ClearShapes;
    // Désélectionne toutes les formes de la liste
    procedure ClearSelection;
    // Supprime toutes les formes qui sont sélectionnées
    procedure RemoveSelectedShape;
  protected
    // Redessine le composant en parcourant la liste des formes et en dessinant chacune d'entre elles
    procedure Paint; override;
  end;

implementation

constructor TDynamicPaintBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // Initialise la liste des formes dynamiques
  FShapes := TList<TDynamicShape>.Create;
  // Associe les gestionnaires d'événements de souris
  Self.OnMouseDown := PaintBoxMouseDown;
  Self.OnMouseMove := PaintBoxMouseMove;
  Self.OnMouseUp   := PaintBoxMouseUp;
end;

destructor TDynamicPaintBox.Destroy;
begin
  // Libère la liste des formes avant de quitter
  FShapes.Free;
  inherited;
end;

procedure TDynamicPaintBox.AddShape(AShape: TDynamicShape);
begin
  // Ajoute la forme reçue dans la liste et déclenche un redessin
  FShapes.Add(AShape);
  Invalidate;
end;

procedure TDynamicPaintBox.AddShape(AType: TShapeType; AWidth, AHeight: Integer);
var
  pos: TPoint;
begin
  // Calcule la position pour centrer la forme dans le TDynamicPaintBox
  pos := GetCenterPosition(AWidth, AHeight);
  // Crée la forme via la méthode factory et l'ajoute à la liste
  AddShape(TDynamicShape.CreateShape(AType, pos.X, pos.Y, AWidth, AHeight));
end;

procedure TDynamicPaintBox.ClearShapes;
begin
  // Efface le contenu de la liste des formes et redessine le composant
  FShapes.Clear;
  Invalidate;
end;

procedure TDynamicPaintBox.ClearSelection;
var
  i: Integer;
begin
  // Parcourt l'ensemble des formes et désélectionne chacune d'elles
  for i := 0 to FShapes.Count - 1 do
    FShapes[i].Selected := False;
  Invalidate;
end;

procedure TDynamicPaintBox.RemoveSelectedShape;
var
  i: Integer;
begin
  // Parcourt la liste dans l'ordre inverse pour supprimer en toute sécurité
  for i := FShapes.Count - 1 downto 0 do
  begin
    if FShapes[i].Selected then
    begin
      FShapes[i].Free;
      FShapes.Delete(i);
    end;
  end;
  Invalidate;
end;

function TDynamicPaintBox.GetCenterPosition(const ShapeWidth, ShapeHeight: Integer): TPoint;
begin
  // Calcule la position X,Y de manière à ce que la forme soit centrée dans le composant
  Result.X := (ClientWidth - ShapeWidth) div 2;
  Result.Y := (ClientHeight - ShapeHeight) div 2;
end;

procedure TDynamicPaintBox.Paint;
var
  Shape: TDynamicShape;
begin
  // Efface le fond en le remplissant de blanc
  Canvas.Brush.Color := clWhite;
  Canvas.FillRect(ClientRect);
  // Parcourt la liste des formes et dessine chacune d'elles sur le canvas
  for Shape in FShapes do
    Shape.Draw(Canvas);
end;

procedure TDynamicPaintBox.RepaintRegion(const ARect: TRect);
var
  AbsRect: TRect;
begin
  // Décale la région spécifiée de la position du composant dans son parent
  AbsRect := ARect;
  OffsetRect(AbsRect, Self.Left, Self.Top);
  // Invalide la région afin de forcer son redessin
  Windows.InvalidateRect(Parent.Handle, @AbsRect, False);
end;

procedure TDynamicPaintBox.PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  // Désélectionne toutes les formes lors du clic
  ClearSelection;
  FCurrentShape := nil;
  // Parcourt les formes de la dernière à la première pour respecter l'ordre visuel
  for i := FShapes.Count - 1 downto 0 do
  begin
    // Si le clic est dans le rectangle englobant d'une forme
    if FShapes[i].HitTest(X, Y) then
    begin
      // Sélectionne la forme et démarre la procédure de déplacement/redimensionnement
      FShapes[i].Selected := True;
      FCurrentShape := FShapes[i];
      FCurrentShape.StartDrag(X, Y);
      // Invalide la région de la forme pour afficher les poignées
      RepaintRegion(FCurrentShape.GetBoundingRect);
      Break;
    end;
  end;
end;

procedure TDynamicPaintBox.PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  OldRect, NewRect, DirtyRect: TRect;
begin
  if Assigned(FCurrentShape) then
  begin
    // Récupère la région avant le déplacement
    OldRect := FCurrentShape.GetBoundingRect;
    // Met à jour la position ou la taille de la forme en fonction du mouvement de la souris
    FCurrentShape.DragTo(X, Y);
    // Récupère la nouvelle région après déplacement/redimensionnement
    NewRect := FCurrentShape.GetBoundingRect;
    // Calcule l'union des deux régions pour limiter la zone à redessiner
    UnionRect(DirtyRect, OldRect, NewRect);
    RepaintRegion(DirtyRect);
  end;
end;

procedure TDynamicPaintBox.PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  DirtyRect: TRect;
begin
  if Assigned(FCurrentShape) then
  begin
    // Récupère la région englobante de la forme pour redessiner
    DirtyRect := FCurrentShape.GetBoundingRect;
    // Termine le processus de déplacement/redimensionnement
    FCurrentShape.EndDrag;
    FCurrentShape := nil;
    RepaintRegion(DirtyRect);
  end;
end;

end.

