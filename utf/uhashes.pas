unit UHashes;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

function FNV1aHash(const S: string): longword; inline;
function FNV1aHashTable(const S: string; const TableSize: longword): longword; inline;
function RSHash(const S: string; const TableSize: longword): longword; inline;

implementation

function FNV1aHash(const S: string): longword;
var
  i: Int32;
const
  FNV_Offset_Basis = 2166136261;
  FNV_Prime = 16777619;
begin
 {$IFOPT Q+}
   {$DEFINE OVERFLOW_ON}
   {$Q-}
 {$ELSE}
   {$UNDEF OVERFLOW_ON}
 {$ENDIF}

  //FNV-1a hash
  Result := FNV_Offset_Basis;
  for i := 1 to Length(s) do
    Result := longword((Result xor byte(s[i])) * FNV_Prime);

 {$IFDEF OVERFLOW_ON}
   {$Q+}
   {$UNDEF OVERFLOW_ON}
 {$ENDIF}
end;

function FNV1aHashTable(const S: string; const TableSize: longword): longword;
var
  i: Int32;
begin
  Result := (FNV1aHash(S) and $7FFFFFFF) mod TableSize;
end;

function RSHash(const S: string; const TableSize: longword): longword;
const
  b = 378551;
var
  a: longword;
  i: longword;
begin
  a := 63689;
  Result := 0;
 {$Q-}
  if length(s) > 0 then
    for i := 1 to Length(S) do
    begin
      Result := (Result * a + Ord(S[i])) mod TableSize;
      a := a * b;
    end;
 {$Q+}
  //Result := (Result and $7FFFFFFF) mod TableSize;
end;

end.

