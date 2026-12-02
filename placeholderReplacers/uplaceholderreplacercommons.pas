unit UPlaceholderReplacerCommons;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils;

type
  TReplacer = function(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;

  TPlaceholderReplacer = record
    Placeholder: String;
    Replacer: TReplacer;
  end;
  TPlaceholderReplacerArray = array of TPlaceholderReplacer;

function ParseFloatStringToNumberString(const Val: String; const Multiplier: Int32 = 1): String;
function GetMassReplacer: TPlaceholderReplacer;
function GetVolumeReplacer: TPlaceholderReplacer;
function GetHitpointsReplacer: TPlaceholderReplacer;
function GetExplosionHitpointsReplacer: TPlaceholderReplacer;
function GetPowerUsageReplacer: TPlaceholderReplacer;
function GetBarrelCountPlaceholder: TPlaceholderReplacer;

implementation

uses
  Math,
  UBlockParsing,
  UTFReader,
  Generics.Collections;

type
  TUTFNodeStack = specialize TStack<TUTFNode>;
  THpFireCountByFileName = specialize THashMap<String, Uint32>;

var
  HpFireCountByFileName: THpFireCountByFileName;

function FindHpFireCountForUTFFile(const FileName: String): Uint32;
var
  UTFFile: TUTFFile;
  NodesToVisit: TUTFNodeStack;
  Node: TUTFNode;
begin
  if not FileExists(FileName) then
    Exit(0);

  if HpFireCountByFileName.ContainsKey(FileName) then
    Exit(HpFireCountByFileName.Items[FileName]);

  Result := 0;
  if not UTFFile.ReadUTFFile(FileName, False) then
  begin
    UTFFile.Free;
    Exit;
  end;
  NodesToVisit := TUTFNodeStack.Create;
  // Virtual root node. Must always exist.
  NodesToVisit.Push(UTFFile.Tree.GetNode(0));
  while NodesToVisit.Count > 0 do
  begin
    Node := NodesToVisit.Pop;
    if Assigned(Node^.SiblingNode) then
      NodesToVisit.Push(Node^.SiblingNode);
    if Node^.Content.Name.ToLower.StartsWith('hpfire') then
      Inc(Result)
    else if Assigned(Node^.ChildNode) then
      NodesToVisit.Push(Node^.ChildNode);
  end;
  UTFFile.Free;
  NodesToVisit.Free;
  HpFireCountByFileName.Add(FileName, Result);
end;

function ParseFloatStringToNumberString(const Val: String; const Multiplier: Int32): String;
var
  Parsed: Single;
begin
  Result := Val;
  if TryStrToFloat(Result, Parsed) then
    Result := (Parsed * Multiplier).ToString(TFloatFormat.ffNumber, 0, 2).TrimRight('0').TrimRight('.');
end;

function MassReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'mass'));
end;

function GetMassReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$mass';
  Result.Replacer := @MassReplacer;
end;

function VolumeReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'volume'));
end;

function GetVolumeReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$volume';
  Result.Replacer := @VolumeReplacer;
end;

function HitpointsReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hit_pts'));
end;

function GetHitpointsReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$hitpoints';
  Result.Replacer := @HitpointsReplacer;
end;

function ExplosionHitpointsReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  HitPts: Single;
  ExplResistance: Single;
begin
  Result := FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hit_pts');
  if TryStrToFloat(Result, HitPts) and TryStrToFloat(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'explosion_resistance'), ExplResistance) then
  begin
    if ExplResistance <> 0 then
    begin
      // Ceil to make sure we never get a zero value, as this would be misleading to the player.
      Result := Single(Ceil(HitPts / ExplResistance)).ToString(TFloatFormat.ffNumber, 0, 0);
    end
    else
      Result := 'Immune';
  end;
end;

function GetExplosionHitpointsReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$explosionHitpoints';
  Result.Replacer := @ExplosionHitpointsReplacer;
end;

function PowerUsageReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  HpFireCount: Uint32;
begin
  HpFireCount := FindHpFireCountForUTFFile(FLDataPath + FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'da_archetype'));
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'power_usage'), Min(1, HpFireCount));
end;

function GetPowerUsageReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$powerUsage';
  Result.Replacer := @PowerUsageReplacer;
end;

function BarrelCountReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := FindHpFireCountForUTFFile(FLDataPath + FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'da_archetype')).ToString;
end;

function GetBarrelCountPlaceholder: TPlaceholderReplacer;
begin
  Result.Placeholder := '$barrels';
  Result.Replacer := @BarrelCountReplacer;
end;

initialization
  HpFireCountByFileName := THpFireCountByFileName.Create;

finalization
  HpFireCountByFileName.Free;

end.
