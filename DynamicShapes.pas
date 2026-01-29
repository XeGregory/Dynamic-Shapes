unit DynamicShapes;

interface

uses
  System.SysUtils, Classes, Vcl.Graphics, System.Types, Math;

// TShapeType représente les différents types de formes disponibles :
// - stRectangle         : rectangle simple
// - stEllipse           : ellipse
// - stPolygon           : triangle (polygone à 3 côtés)
// - stRoundedRectangle  : rectangle avec coins arrondis
// - stDiamond           : losange
// - stStar              : étoile à 5 branches
// - stHexagon           : hexagone régulier
// - stPentagon          : pentagone régulier
type
  TShapeType = (stRectangle, stEllipse, stPolygon, stRoundedRectangle, stDiamond,
                stStar, stHexagon, stPentagon);

// TResizeHandle représente les différents emplacements des poignées de redimensionnement.
type
  TResizeHandle = (rhNone, rhTopLeft, rhTop, rhTopRight,
                   rhRight, rhBottomRight, rhBottom, rhBottomLeft, rhLeft);

// TDynamicShape est la classe de base abstraite pour toutes les formes dynamiques.
// Elle gère la géométrie (position et dimensions), le déplacement, le redimensionnement,
// la sélection, le dessin des poignées et les couleurs par défaut.
type
  TDynamicShape = class
  protected
    // Coordonnées (coin supérieur gauche) et dimensions de la forme.
    FX, FY, FWidth, FHeight: Integer;
    // Indique si la forme est en cours de déplacement.
    FDragging: Boolean;
    // Poignée de redimensionnement active.
    FActiveHandle: TResizeHandle;
    // Décalages utilisés lors du déplacement.
    FDragOffsetX, FDragOffsetY: Integer;
    // Indique si la forme est sélectionnée pour afficher les poignées.
    FSelected: Boolean;
    // Couleurs par défaut pour toutes les formes.
    FFillColor: TColor;
    FPenColor: TColor;
    // Taille des poignées.
    const HANDLE_SIZE = 8;
    // Renvoie le rectangle occupé par une poignée spécifiée.
    function GetHandleRect(Handle: TResizeHandle): TRect;
    // Détermine si le point (X, Y) se trouve sur une poignée et retourne le type de poignée.
    function GetResizeHandle(X, Y: Integer): TResizeHandle;
    // Dessine les poignées sur le Canvas.
    procedure DrawHandles(Canvas: TCanvas); virtual;
    // Redimensionne la forme en fonction de la poignée active et de la nouvelle position.
    procedure ResizeShape(AX, AY: Integer); virtual;
  public
    // Constructeur qui initialise la position, les dimensions et les états par défaut.
    constructor Create(AX, AY, AWidth, AHeight: Integer);
    // Méthode abstraite de dessin ; chaque classe dérivée doit l'implémenter.
    procedure Draw(Canvas: TCanvas); virtual; abstract;
    // Teste si le point (X, Y) se trouve dans le rectangle englobant de la forme.
    function HitTest(X, Y: Integer): Boolean; virtual;
    // Renvoie le rectangle englobant de la forme. Si sélectionnée, inclut l'espace occupé par les poignées.
    function GetBoundingRect: TRect;
    // Lance le processus de déplacement ou de redimensionnement.
    procedure StartDrag(AX, AY: Integer);
    // Met à jour la position ou la taille de la forme pendant le déplacement/redimensionnement.
    procedure DragTo(AX, AY: Integer);
    // Termine le déplacement/redimensionnement.
    procedure EndDrag;
    // Méthode factory pour créer dynamiquement une forme en fonction du type demandé.
    class function CreateShape(AType: TShapeType; AX, AY, AWidth, AHeight: Integer): TDynamicShape; static;
    // Propriétés en lecture seule.
    property X: Integer read FX;
    property Y: Integer read FY;
    property Width: Integer read FWidth;
    property Height: Integer read FHeight;
    // Indique si la forme est sélectionnée (affiche les poignées).
    property Selected: Boolean read FSelected write FSelected;
    // Propriétés modifiables pour les couleurs.
    property FillColor: TColor read FFillColor write FFillColor;
    property PenColor: TColor read FPenColor write FPenColor;
  end;

// TDynamicRectangle dessine un rectangle simple.
type
  TDynamicRectangle = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicEllipse dessine une ellipse.
type
  TDynamicEllipse = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicPolygon dessine un triangle (polygone à 3 côtés) occupant le rectangle englobant.
// La méthode HitTest est surchargée pour utiliser le test du rectangle.
type
  TDynamicPolygon = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
    function HitTest(X, Y: Integer): Boolean; override;
  end;

// TDynamicRoundedRectangle dessine un rectangle avec des coins arrondis.
type
  TDynamicRoundedRectangle = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicDiamond dessine un losange inscrit dans le rectangle englobant.
type
  TDynamicDiamond = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicStar dessine une étoile à 5 branches.
type
  TDynamicStar = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicHexagon dessine un hexagone régulier inscrit dans le rectangle englobant.
type
  TDynamicHexagon = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

// TDynamicPentagon dessine un pentagone régulier inscrit dans le rectangle englobant.
type
  TDynamicPentagon = class(TDynamicShape)
  public
    procedure Draw(Canvas: TCanvas); override;
  end;

implementation

{ TDynamicShape }

constructor TDynamicShape.Create(AX, AY, AWidth, AHeight: Integer);
begin
  // Initialise la position et les dimensions.
  FX := AX;
  FY := AY;
  FWidth := AWidth;
  FHeight := AHeight;
  // Initialisation de l'état de déplacement.
  FDragging := False;
  FActiveHandle := rhNone;
  FDragOffsetX := 0;
  FDragOffsetY := 0;
  FSelected := False;
  // Affecte des couleurs fixes : remplissage clSkyBlue, contour clBlue.
  FFillColor := clSkyBlue;
  FPenColor := clBlue;
end;

function TDynamicShape.GetHandleRect(Handle: TResizeHandle): TRect;
var
  CenterX, CenterY: Integer;
begin
  // Calcule le rectangle correspondant à la poignée selon sa position.
  case Handle of
    rhTopLeft:
      Result := Rect(FX, FY, FX + HANDLE_SIZE, FY + HANDLE_SIZE);
    rhTop:
      begin
        CenterX := FX + FWidth div 2;
        Result := Rect(CenterX - HANDLE_SIZE div 2, FY,
                       CenterX + HANDLE_SIZE div 2, FY + HANDLE_SIZE);
      end;
    rhTopRight:
      Result := Rect(FX + FWidth - HANDLE_SIZE, FY, FX + FWidth, FY + HANDLE_SIZE);
    rhRight:
      begin
        CenterY := FY + FHeight div 2;
        Result := Rect(FX + FWidth - HANDLE_SIZE, CenterY - HANDLE_SIZE div 2,
                       FX + FWidth, CenterY + HANDLE_SIZE div 2);
      end;
    rhBottomRight:
      Result := Rect(FX + FWidth - HANDLE_SIZE, FY + FHeight - HANDLE_SIZE,
                     FX + FWidth, FY + FHeight);
    rhBottom:
      begin
        CenterX := FX + FWidth div 2;
        Result := Rect(CenterX - HANDLE_SIZE div 2, FY + FHeight - HANDLE_SIZE,
                       CenterX + HANDLE_SIZE div 2, FY + FHeight);
      end;
    rhBottomLeft:
      Result := Rect(FX, FY + FHeight - HANDLE_SIZE, FX + HANDLE_SIZE, FY + FHeight);
    rhLeft:
      begin
        CenterY := FY + FHeight div 2;
        Result := Rect(FX, CenterY - HANDLE_SIZE div 2, FX + HANDLE_SIZE, CenterY + HANDLE_SIZE div 2);
      end;
  else
    Result := Rect(0, 0, 0, 0);
  end;
end;

function TDynamicShape.GetResizeHandle(X, Y: Integer): TResizeHandle;
var
  Handle: TResizeHandle;
begin
  // Parcourt les poignées pour déterminer si le point (X, Y) se trouve dans l'une d'elles.
  Result := rhNone;
  for Handle := Low(TResizeHandle) to High(TResizeHandle) do
    if (Handle <> rhNone) and PtInRect(GetHandleRect(Handle), Point(X, Y)) then
    begin
      Result := Handle;
      Exit;
    end;
end;

procedure TDynamicShape.DrawHandles(Canvas: TCanvas);
var
  Handle: TResizeHandle;
  hr: TRect;
begin
  // Dessine chaque poignée avec un fond noir et un contour blanc.
  Canvas.Brush.Color := clBlack;
  for Handle := Low(TResizeHandle) to High(TResizeHandle) do
  begin
    if Handle <> rhNone then
    begin
      hr := GetHandleRect(Handle);
      Canvas.FillRect(hr);
      Canvas.Pen.Color := clWhite;
      Canvas.Rectangle(hr);
    end;
  end;
end;

procedure TDynamicShape.ResizeShape(AX, AY: Integer);
const
  MIN_SIZE = 20; // Taille minimale autorisée pour la forme.
var
  oldRight, oldBottom: Integer;
begin
  // Stocke la position actuelle du coin inférieur droit.
  oldRight := FX + FWidth;
  oldBottom := FY + FHeight;
  // Modifie la position et les dimensions en fonction de la poignée active.
  case FActiveHandle of
    rhTopLeft:
      begin
        FX := AX;
        FY := AY;
        FWidth := oldRight - FX;
        FHeight := oldBottom - FY;
      end;
    rhTop:
      begin
        FY := AY;
        FHeight := oldBottom - FY;
      end;
    rhTopRight:
      begin
        FY := AY;
        FWidth := AX - FX;
        FHeight := oldBottom - FY;
      end;
    rhRight:
      FWidth := AX - FX;
    rhBottomRight:
      begin
        FWidth := AX - FX;
        FHeight := AY - FY;
      end;
    rhBottom:
      FHeight := AY - FY;
    rhBottomLeft:
      begin
        FX := AX;
        FWidth := oldRight - FX;
        FHeight := AY - FY;
      end;
    rhLeft:
      begin
        FX := AX;
        FWidth := oldRight - FX;
      end;
  end;
  // Assure que la taille ne descend pas en dessous de la taille minimale.
  if FWidth < MIN_SIZE then FWidth := MIN_SIZE;
  if FHeight < MIN_SIZE then FHeight := MIN_SIZE;
end;

function TDynamicShape.HitTest(X, Y: Integer): Boolean;
begin
  // Teste si le point (X, Y) se trouve dans le rectangle englobant de la forme.
  Result := (X >= FX) and (X <= FX + FWidth) and
            (Y >= FY) and (Y <= FY + FHeight);
end;

function TDynamicShape.GetBoundingRect: TRect;
begin
  // Retourne le rectangle englobant de la forme, incluant les poignées si la forme est sélectionnée.
  Result := Rect(FX, FY, FX + FWidth, FY + FHeight);
  if FSelected then
    InflateRect(Result, HANDLE_SIZE, HANDLE_SIZE);
end;

procedure TDynamicShape.StartDrag(AX, AY: Integer);
var
  ResHandle: TResizeHandle;
begin
  // Vérifie si le clic se situe sur une poignée et définit la poignée active.
  ResHandle := GetResizeHandle(AX, AY);
  if ResHandle <> rhNone then
    FActiveHandle := ResHandle
  else if HitTest(AX, AY) then
  begin
    // Si le clic est dans la forme, démarre le déplacement.
    FDragging := True;
    FDragOffsetX := AX - FX;
    FDragOffsetY := AY - FY;
  end;
end;

procedure TDynamicShape.DragTo(AX, AY: Integer);
begin
  // Si la forme est en déplacement, ajuste sa position en tenant compte des décalages.
  if FDragging then
  begin
    FX := AX - FDragOffsetX;
    FY := AY - FDragOffsetY;
  end
  else if FActiveHandle <> rhNone then
    // Sinon, si une poignée est active, redimensionne la forme.
    ResizeShape(AX, AY);
end;

procedure TDynamicShape.EndDrag;
begin
  // Termine le déplacement ou le redimensionnement.
  FDragging := False;
  FActiveHandle := rhNone;
end;

class function TDynamicShape.CreateShape(AType: TShapeType; AX, AY, AWidth, AHeight: Integer): TDynamicShape;
begin
  // Instancie une forme dérivée en fonction du type demandé.
  case AType of
    stRectangle:         Result := TDynamicRectangle.Create(AX, AY, AWidth, AHeight);
    stEllipse:           Result := TDynamicEllipse.Create(AX, AY, AWidth, AHeight);
    stPolygon:           Result := TDynamicPolygon.Create(AX, AY, AWidth, AHeight);
    stRoundedRectangle:  Result := TDynamicRoundedRectangle.Create(AX, AY, AWidth, AHeight);
    stDiamond:           Result := TDynamicDiamond.Create(AX, AY, AWidth, AHeight);
    stStar:              Result := TDynamicStar.Create(AX, AY, AWidth, AHeight);
    stHexagon:           Result := TDynamicHexagon.Create(AX, AY, AWidth, AHeight);
    stPentagon:          Result := TDynamicPentagon.Create(AX, AY, AWidth, AHeight);
  else
    Result := nil;
  end;
end;

{ TDynamicRectangle }

procedure TDynamicRectangle.Draw(Canvas: TCanvas);
var
  RectShape: TRect;
begin
  // Calcule le rectangle de la forme.
  RectShape := Rect(FX, FY, FX + FWidth, FY + FHeight);
  // Remplit le rectangle avec la couleur de remplissage et trace le contour.
  Canvas.Brush.Color := FFillColor;
  Canvas.FillRect(RectShape);
  Canvas.Pen.Color := FPenColor;
  Canvas.Rectangle(RectShape);
  // Dessine les poignées si la forme est sélectionnée.
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicEllipse }

procedure TDynamicEllipse.Draw(Canvas: TCanvas);
var
  RectShape: TRect;
begin
  // Calcule l'ellipse englobante de la forme.
  RectShape := Rect(FX, FY, FX + FWidth, FY + FHeight);
  Canvas.Brush.Color := FFillColor;
  Canvas.Ellipse(RectShape);
  Canvas.Pen.Color := FPenColor;
  Canvas.Ellipse(RectShape);
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicPolygon (Triangle) }

procedure TDynamicPolygon.Draw(Canvas: TCanvas);
var
  Points: array[0..2] of TPoint;
begin
  // Détermine les trois sommets du triangle.
  Points[0] := Point(FX + FWidth div 2, FY);
  Points[1] := Point(FX, FY + FHeight);
  Points[2] := Point(FX + FWidth, FY + FHeight);
  Canvas.Brush.Color := FFillColor;
  Canvas.Pen.Color := FPenColor;
  Canvas.Polygon(Points);
  if FSelected then DrawHandles(Canvas);
end;

function TDynamicPolygon.HitTest(X, Y: Integer): Boolean;
begin
  // Utilise le test de la classe de base basé sur le rectangle englobant.
  Result := inherited HitTest(X, Y);
end;

{ TDynamicRoundedRectangle }

procedure TDynamicRoundedRectangle.Draw(Canvas: TCanvas);
var
  RectShape: TRect;
  ArcWidth, ArcHeight: Integer;
begin
  // Calcule le rectangle englobant.
  RectShape := Rect(FX, FY, FX + FWidth, FY + FHeight);
  // Détermine la taille des coins arrondis.
  ArcWidth := 20;
  ArcHeight := 20;
  Canvas.Brush.Color := FFillColor;
  // Dessine un rectangle avec coins arrondis.
  Canvas.RoundRect(RectShape.Left, RectShape.Top, RectShape.Right, RectShape.Bottom, ArcWidth, ArcHeight);
  Canvas.Pen.Color := FPenColor;
  Canvas.RoundRect(RectShape.Left, RectShape.Top, RectShape.Right, RectShape.Bottom, ArcWidth, ArcHeight);
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicDiamond }

procedure TDynamicDiamond.Draw(Canvas: TCanvas);
var
  Points: array[0..3] of TPoint;
begin
  // Calcule les quatre points pour dessiner un losange inscrit dans le rectangle.
  Points[0] := Point(FX, FY + FHeight div 2);
  Points[1] := Point(FX + FWidth div 2, FY);
  Points[2] := Point(FX + FWidth, FY + FHeight div 2);
  Points[3] := Point(FX + FWidth div 2, FY + FHeight);
  Canvas.Brush.Color := FFillColor;
  Canvas.Pen.Color := FPenColor;
  Canvas.Polygon(Points);
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicStar }

procedure TDynamicStar.Draw(Canvas: TCanvas);
var
  i: Integer;
  NumPoints: Integer;
  Points: array of TPoint;
  cx, cy: Integer;
  OuterRadius, InnerRadius: Double;
  Angle, DeltaAngle: Double;
begin
  // L'étoile est dessinée en alternant 10 points (5 extérieurs et 5 intérieurs).
  NumPoints := 10;
  SetLength(Points, NumPoints);
  cx := FX + FWidth div 2;
  cy := FY + FHeight div 2;
  OuterRadius := Min(FWidth, FHeight) / 2;
  InnerRadius := OuterRadius / 2.5;
  DeltaAngle := 2 * Pi / NumPoints;
  for i := 0 to NumPoints - 1 do
  begin
    Angle := i * DeltaAngle - Pi / 2;
    if i mod 2 = 0 then
      Points[i] := Point(cx + Round(OuterRadius * Cos(Angle)),
                         cy + Round(OuterRadius * Sin(Angle)))
    else
      Points[i] := Point(cx + Round(InnerRadius * Cos(Angle)),
                         cy + Round(InnerRadius * Sin(Angle)));
  end;
  Canvas.Brush.Color := FFillColor;
  Canvas.Pen.Color := FPenColor;
  Canvas.Polygon(Points);
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicHexagon }

procedure TDynamicHexagon.Draw(Canvas: TCanvas);
var
  i: Integer;
  NumPoints: Integer;
  Points: array of TPoint;
  cx, cy: Integer;
  Radius: Double;
  Angle, DeltaAngle: Double;
begin
  // Un hexagone a 6 sommets répartis uniformément autour du centre.
  NumPoints := 6;
  SetLength(Points, NumPoints);
  cx := FX + FWidth div 2;
  cy := FY + FHeight div 2;
  Radius := Min(FWidth, FHeight) / 2;
  DeltaAngle := 2 * Pi / NumPoints;
  for i := 0 to NumPoints - 1 do
  begin
    Angle := i * DeltaAngle - Pi / 2;
    Points[i] := Point(cx + Round(Radius * Cos(Angle)),
                       cy + Round(Radius * Sin(Angle)));
  end;
  Canvas.Brush.Color := FFillColor;
  Canvas.Pen.Color := FPenColor;
  Canvas.Polygon(Points);
  if FSelected then DrawHandles(Canvas);
end;

{ TDynamicPentagon }

procedure TDynamicPentagon.Draw(Canvas: TCanvas);
var
  i: Integer;
  NumPoints: Integer;
  Points: array of TPoint;
  cx, cy: Integer;
  Radius: Double;
  Angle, DeltaAngle: Double;
begin
  // Un pentagone a 5 sommets répartis uniformément autour du centre.
  NumPoints := 5;
  SetLength(Points, NumPoints);
  cx := FX + FWidth div 2;
  cy := FY + FHeight div 2;
  Radius := Min(FWidth, FHeight) / 2;
  DeltaAngle := 2 * Pi / NumPoints;
  for i := 0 to NumPoints - 1 do
  begin
    Angle := i * DeltaAngle - Pi / 2;
    Points[i] := Point(cx + Round(Radius * Cos(Angle)),
                       cy + Round(Radius * Sin(Angle)));
  end;
  Canvas.Brush.Color := FFillColor;
  Canvas.Pen.Color := FPenColor;
  Canvas.Polygon(Points);
  if FSelected then DrawHandles(Canvas);
end;

end.

