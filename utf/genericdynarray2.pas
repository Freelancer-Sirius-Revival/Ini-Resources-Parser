unit genericdynarray2;

{ Code written by Schmackbolzen and Skotty }

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

type
  generic TGenericDynArray<_T> = object
  private
    type PointAt = ^_T;
    procedure SetValue(index:integer;const value:_T); inline;
    function GetValue(index:integer):_T; inline;
  var
    RealLength, SimulatedLength: cardinal;
    dynarray: array of PointAt;
    {$IfDef Debug}
    FInitialized: UInt32;
    FInitAddress: Pointer;
    {$EndIf}
  public
    procedure init; inline;
    procedure resize(const newLength: cardinal); inline;
    function high: integer; inline;
    function length: cardinal; inline;
    function AppendI: cardinal; inline;
    function Append: PointAt; inline;
    function GetAtIndex(const index: cardinal): PointAt; inline;
    function GetLastEntry: PointAt; inline;
    procedure FreeUnused; inline;
    property Data[Index: Integer]: _T read GetValue write SetValue; Default;
    procedure Free; inline;
  end;

implementation

procedure TGenericDynArray.SetValue(index:integer; const value:_T); inline;
begin
  dynarray[Index]^:=value;
end;

function TGenericDynArray.GetValue(index:integer):_T; inline;
begin
  result:=dynarray[Index]^;
end;

function TGenericDynArray.AppendI: cardinal; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Result := SimulatedLength;
  resize(SimulatedLength + 1);
end;

function TGenericDynArray.Append: PointAt; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  resize(SimulatedLength + 1);
  Result := GetLastEntry;
end;

procedure TGenericDynArray.FreeUnused; inline;
var
  i: integer;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  if RealLength <> SimulatedLength then
  begin
    for i := RealLength - 1 downto SimulatedLength do
      dispose(dynarray[i]);
    SetLength(dynarray, SimulatedLength);
    RealLength := SimulatedLength;
  end;
end;

procedure TGenericDynArray.Free;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Resize(0);
  FreeUnused;
end;

function TGenericDynArray.length: cardinal; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Result := SimulatedLength;
end;

function TGenericDynArray.GetLastEntry: PointAt; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Result := dynarray[high];
end;

function TGenericDynArray.GetAtIndex(const index: cardinal): PointAt; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Result := dynarray[index];
end;

function TGenericDynArray.high: integer; inline;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  Result := SimulatedLength - 1;
end;

procedure TGenericDynArray.init; inline;
begin
  {$IfDef Debug}
  FInitialized := InitVal;
  FInitAddress := @self;
  {$EndIf}
  RealLength := 0;
  setlength(dynarray, RealLength);
  SimulatedLength := 0;
end;

procedure TGenericDynArray.resize(const newLength: cardinal); inline;
var
  oldLength: cardinal;
  i: integer;
begin
  {$IfDef Debug}
  Assert(FInitialized = InitVal, 'Not initialized!');
  Assert(FInitAddress = @self, 'Copy used!');
  {$EndIf}
  oldLength := RealLength;
  SimulatedLength := newLength;
  if RealLength = 0 then
    RealLength := newLength
  else if RealLength * 2 < newlength then
    RealLength := newlength
  else if RealLength < newlength then
    RealLength := RealLength * 2;

  if oldLength <> RealLength then
  begin
    setlength(dynarray, RealLength);
    for i := oldLength to RealLength - 1 do
    begin
      New(dynarray[i]);
    end;
  end;
end;

end.
