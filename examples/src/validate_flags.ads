with Las_Spot.Validate;

--  Shared by the example tools: human-readable list of the checks
--  that failed in a validation report ("" when the file is valid).
package Validate_Flags is

   function Failed (R : Las_Spot.Validate.Report) return String;

end Validate_Flags;
