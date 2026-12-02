unit UThrusterPlaceholders;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  UPlaceholderReplacerCommons;

function GetThrusterPlaceholderReplacers: TPlaceholderReplacerArray;

implementation

uses
  UBlockParsing;

function ForceReplacer(const FLDataPath: String; const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  Force: String;
  ParsedForce: Single;
begin
  Result := '';
  Force := FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'max_force');
  if TryStrToFloat(Force, ParsedForce) then
    Result := ParseFloatStringToNumberString((ParsedForce / 600).ToString); // 600 being the default Fighter/Freighter linear drag.
end;

function GetThrusterPlaceholderReplacers: TPlaceholderReplacerArray;
begin
  Result := nil;
  SetLength(Result, 6);

  Result[0].Placeholder := '$speed';
  Result[0].Replacer := @ForceReplacer;

  Result[1] := GetPowerUsageReplacer;
  Result[2] := GetHitpointsReplacer;  
  Result[3] := GetExplosionHitpointsReplacer;
  Result[4] := GetMassReplacer;
  Result[5] := GetVolumeReplacer;
end;

end.
