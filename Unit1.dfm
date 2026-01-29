object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Dynamic Shapes'
  ClientHeight = 495
  ClientWidth = 790
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  TextHeight = 15
  object ToolBar1: TToolBar
    Left = 0
    Top = 0
    Width = 790
    Height = 23
    AutoSize = True
    ButtonHeight = 23
    ButtonWidth = 110
    Caption = 'ToolBar1'
    ShowCaptions = True
    TabOrder = 0
    object ToolButton1: TToolButton
      Left = 0
      Top = 0
      AutoSize = True
      Caption = 'Rectangle'
      ImageIndex = 0
      OnClick = ToolButton1Click
    end
    object ToolButton2: TToolButton
      Left = 63
      Top = 0
      AutoSize = True
      Caption = 'Ellipse'
      ImageIndex = 1
      OnClick = ToolButton2Click
    end
    object ToolButton3: TToolButton
      Left = 107
      Top = 0
      AutoSize = True
      Caption = 'Polygon'
      ImageIndex = 2
      OnClick = ToolButton3Click
    end
    object ToolButton4: TToolButton
      Left = 162
      Top = 0
      Caption = 'Rounded Rectangle'
      ImageIndex = 3
      OnClick = ToolButton4Click
    end
    object ToolButton5: TToolButton
      Left = 272
      Top = 0
      AutoSize = True
      Caption = 'Diamond'
      ImageIndex = 4
      OnClick = ToolButton5Click
    end
    object ToolButton6: TToolButton
      Left = 332
      Top = 0
      AutoSize = True
      Caption = 'Star'
      ImageIndex = 5
      OnClick = ToolButton6Click
    end
    object ToolButton7: TToolButton
      Left = 363
      Top = 0
      AutoSize = True
      Caption = 'Hexagon'
      ImageIndex = 6
      OnClick = ToolButton7Click
    end
    object ToolButton8: TToolButton
      Left = 421
      Top = 0
      AutoSize = True
      Caption = 'Pentagon'
      ImageIndex = 7
      OnClick = ToolButton8Click
    end
  end
end
