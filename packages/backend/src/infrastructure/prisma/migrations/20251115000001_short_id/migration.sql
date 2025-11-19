CREATE FUNCTION "sp_obfuscate_id"("id" BIGINT)
RETURNS BIGINT
LANGUAGE 'plpgsql'
SECURITY INVOKER
AS $BODY$
DECLARE
"const_position_change_dictionary" INT[][] := ARRAY[
    ARRAY[0,60],  ARRAY[1,44],  ARRAY[2,59],  ARRAY[3,31],
    ARRAY[4,19],  ARRAY[5,25],  ARRAY[6,16],  ARRAY[7,29],
    ARRAY[8,42],  ARRAY[9,28],  ARRAY[10,36], ARRAY[11,18],
    ARRAY[12,14], ARRAY[13,33], ARRAY[14,12], ARRAY[15,6],
    ARRAY[16,15], ARRAY[17,47], ARRAY[18,11], ARRAY[19,41],
    ARRAY[20,21], ARRAY[21,22], ARRAY[22,23], ARRAY[23,20],
    ARRAY[24,37], ARRAY[25,5],  ARRAY[26,27], ARRAY[27,26],
    ARRAY[28,9],  ARRAY[29,43], ARRAY[30,45], ARRAY[31,3],
    ARRAY[32,40], ARRAY[33,49], ARRAY[34,38], ARRAY[35,57],
    ARRAY[36,10], ARRAY[37,46], ARRAY[38,34], ARRAY[39,58],
    ARRAY[40,32], ARRAY[41,4],  ARRAY[42,17], ARRAY[43,13],
    ARRAY[44,7],  ARRAY[45,30], ARRAY[46,24], ARRAY[47,8],
    ARRAY[48,56], ARRAY[49,35], ARRAY[50,51], ARRAY[51,50],
    ARRAY[52,55], ARRAY[53,54], ARRAY[54,53], ARRAY[55,52],
    ARRAY[56,48], ARRAY[57,39], ARRAY[58,2],  ARRAY[59,0],
    ARRAY[60,1]
  ];
  "const_xor_mask" BIT(61) := x'186a1d7d1d5fec1b'::BIT(61);
  "const_max_61_bit_value" BIGINT := B'1111111111111111111111111111111111111111111111111111111111111'::BIT(61)::BIGINT;  -- 2 305 843 009 213 693 951
  "v_original_bit" INT;
  "v_obfuscated_bit" INT;
  "v_original_bit_mask" BIT(61);
  "v_obfuscated_bit_mask" BIT(61);
  "v_xor_masked_id" BIT(61);
  "v_obfuscated_id" BIT(61) := B'0'::BIT(61);
BEGIN
  IF "id" < 0::BIGINT OR "id" > "const_max_61_bit_value" THEN
    RAISE EXCEPTION 'Obfuscate ID out of range [0..%]. Value: %', "const_max_61_bit_value", "id";
  END IF;

  "v_xor_masked_id" := "id"::BIT(61) # "const_xor_mask";

  FOR i IN 1..ARRAY_LENGTH("const_position_change_dictionary", 1) LOOP
    "v_original_bit" := "const_position_change_dictionary"[i][1];
    "v_obfuscated_bit" := "const_position_change_dictionary"[i][2];

    -- RAISE NOTICE '| % | % |', "v_original_bit", "v_obfuscated_bit";

    "v_original_bit_mask" := (1::BIGINT)::BIT(61) << "v_original_bit";
    "v_obfuscated_bit_mask" := (1::BIGINT)::BIT(61) << "v_obfuscated_bit";

    IF ("v_xor_masked_id" & "v_original_bit_mask") = "v_original_bit_mask" THEN
      -- set bit
      "v_obfuscated_id" := "v_obfuscated_id" | "v_obfuscated_bit_mask";
    END IF;
  END LOOP;

  -- RAISE NOTICE 'Obfuscate value %D (% B) -> %D (% B)', "id"::BIGINT, "id"::BIT(61), "v_obfuscated_id"::BIGINT, "v_obfuscated_id";
  RETURN "v_obfuscated_id"::BIGINT;
END;$BODY$;

COMMENT ON FUNCTION "sp_obfuscate_id"(BIGINT)
IS 'This function pseudo randomize BIGINT value in range [0 .. 2 305 843 009 213 693 951].';

CREATE FUNCTION "sp_short_id"("id" BIGINT)
RETURNS CHAR(11)
LANGUAGE 'plpgsql'
SECURITY INVOKER
AS $BODY$
    DECLARE
    "const_alphabet" CHAR[] := ARRAY[
        '1','2','3','4','5','6','7','8','9',
        'A','B','C','D','E','F','G','H',    'J','K','L','M','N',    'P','Q','R','S','T','U','V','W','X','Y','Z',
        'a','b','c','d','e','f','g','h','i','j','k',    'm','n','o','p','q','r','s','t','u','v','w','x','y','z'
    ];
    "const_11_divisor" BIGINT = 9::BIGINT  * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58;
    "const_10_divisor" BIGINT = 58::BIGINT * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58;
    "const_9_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58 * 58 * 58 * 58 * 58 * 58;
    "const_8_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58 * 58 * 58 * 58 * 58;
    "const_7_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58 * 58 * 58 * 58;
    "const_6_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58 * 58 * 58;
    "const_5_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58 * 58;
    "const_4_divisor"  BIGINT = 58::BIGINT * 58 * 58 * 58;
    "const_3_divisor"  BIGINT = 58::BIGINT * 58 * 58;
    "const_2_divisor"  BIGINT = 58::BIGINT * 58;
    "const_1_divisor"  BIGINT = 58::BIGINT;
    "v_remainder" BIGINT;
    "v_digit" SMALLINT;
    "v_obfuscated_id" CHAR(11);
BEGIN
    IF "id" < 0::BIGINT OR "id" >= "const_11_divisor" THEN
        -- 0                   is first  value '11111111111'. Use to check: SELECT "sp_short_id"(0::BIGINT);
        -- 3877237862094652415 is latest value '9zzzzzzzzzz'. Use to check: SELECT "sp_short_id"(3877237862094652415::BIGINT);
        RAISE EXCEPTION 'Short ID out of range [0..%]. Value: %', "const_11_divisor", "id";
    END IF;

    -- RAISE NOTICE 'Digit 11: %', "const_11_divisor";
    -- RAISE NOTICE 'Digit 10: %', "const_10_divisor";
    -- RAISE NOTICE 'Digit  9: %', "const_9_divisor";
    -- RAISE NOTICE 'Digit  8: %', "const_8_divisor";
    -- RAISE NOTICE 'Digit  7: %', "const_7_divisor";
    -- RAISE NOTICE 'Digit  6: %', "const_6_divisor";
    -- RAISE NOTICE 'Digit  5: %', "const_5_divisor";
    -- RAISE NOTICE 'Digit  4: %', "const_4_divisor";
    -- RAISE NOTICE 'Digit  3: %', "const_3_divisor";
    -- RAISE NOTICE 'Digit  2: %', "const_2_divisor";
    -- RAISE NOTICE 'Digit  1: %', "const_1_divisor";

    "v_remainder" = "id";
    "v_obfuscated_id" := '';

    "v_digit" := "v_remainder" / "const_10_divisor";
    "v_remainder" := MOD("v_remainder", "const_10_divisor");
    -- RAISE NOTICE 'Digit 10: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_9_divisor";
    "v_remainder" := MOD("v_remainder", "const_9_divisor");
    -- RAISE NOTICE 'Digit  9: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_8_divisor";
    "v_remainder" := MOD("v_remainder", "const_8_divisor");
    -- RAISE NOTICE 'Digit  8: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_7_divisor";
    "v_remainder" := MOD("v_remainder", "const_7_divisor");
    -- RAISE NOTICE 'Digit  7: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_6_divisor";
    "v_remainder" := MOD("v_remainder", "const_6_divisor");
    -- RAISE NOTICE 'Digit  6: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_5_divisor";
    "v_remainder" := MOD("v_remainder", "const_5_divisor");
    -- RAISE NOTICE 'Digit  5: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];


    "v_digit" := "v_remainder" / "const_4_divisor";
    "v_remainder" := MOD("v_remainder", "const_4_divisor");
    -- RAISE NOTICE 'Digit  4: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_3_divisor";
    "v_remainder" := MOD("v_remainder", "const_3_divisor");
    -- RAISE NOTICE 'Digit  3: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_2_divisor";
    "v_remainder" := MOD("v_remainder", "const_2_divisor");
    -- RAISE NOTICE 'Digit  2: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder" / "const_1_divisor";
    "v_remainder" := MOD("v_remainder", "const_1_divisor");
    -- RAISE NOTICE 'Digit  1: %. Reminder: %', "v_digit", "v_remainder";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    "v_digit" := "v_remainder";
    -- RAISE NOTICE 'Digit  0: %. Reminder: 0', "v_digit";
    "v_obfuscated_id" := "v_obfuscated_id" || "const_alphabet"["v_digit" + 1];

    RETURN "v_obfuscated_id";
END;$BODY$;

COMMENT ON FUNCTION "sp_short_id"(BIGINT)
IS 'This function translates BIGINT value in range [0 .. 3 877 237 862 094 652 415] to short ID using Base58-like alphabet in range [111 1111 1111 .. 9zz zzzz zzzz].';
