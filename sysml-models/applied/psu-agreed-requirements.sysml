package LinearDcPsu {
    doc
    /*
     * Industrial linear DC power supply for measurement and control.
     * Models the agreed requirements R-0, R-IN-1, R-OUT-1,
     * R-MECH-1, R-NOISE-1, design decisions D-1, D-2 and D-3, and the full
     * design per PCBA design brief v0.1 (package Design and the parts
     * inside Architecture::PowerSupplyUnit).
     * Removed / changed decisions: R-OUT-1 +15 V rail current changed
     * from 0.025 A to 0.030 A by D-2 (Requirements::FixedDcRails
     * posFifteenCurrent and Architecture::PowerSupplyUnit railPosFifteen
     * ratedCurrent, plus the R-OUT-1 doc text). No TBD removed. The +24 V
     * rail is dropped by D-1 (recorded earlier, not a removal here).
     * Rectifier changed from two diodes (D1, D2) to a four-diode full
     * bridge (D1-D4, Vishay UF4004) on the 15-0-15 winding, center tap =
     * 0 V, by decision D-3 (2026-11-30) (Design::CenterTapRectifier).
     * Mains-side items are OWNER-CHECK and not approved.
     */

    package Requirements {
        private import ISQ::*;
        private import SI::*;

        requirement def <'R-0'> CleanLinearPowerPurpose {
            doc
            /*
             * Provide clean DC power via linear (non-switching) regulation to
             * sensors and analog circuits (op amps, AD/DA converters) in
             * industrial measurement and control, so that they are unaffected
             * by noise and EMI from switching power supplies and from high-EMI
             * sources such as motors.
             */
            subject psu : Architecture::PowerSupplyUnit;
        }

        requirement def <'R-IN-1'> SelectableAcInput {
            doc
            /*
             * AC input 110 VAC or 220 VAC, selected by a switch.
             * Safety note: this is a mains input; the owner checks the mains
             * side. Distinct from the 115/230 V transformer primary of D-1.
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute lowMainsVoltage : ElectricPotentialValue = 110 [V];
            attribute highMainsVoltage : ElectricPotentialValue = 220 [V];
        }

        requirement def <'R-OUT-1'> FixedDcRails {
            doc
            /*
             * Fixed DC output rails: +15 V at 30 mA (raised from 25 mA by
             * decision D-2; sensors share the +15 V rail), -15 V at 25 mA,
             * +5 V at 50 mA, +12 V at 50 mA. Rails need not be symmetric (D-2).
             * Note: the rail voltages are soft (may be revisited).
             * The +24 V rail is dropped (decision D-1).
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute posFifteenVoltage : ElectricPotentialValue = 15 [V];
            attribute posFifteenCurrent : ElectricCurrentValue = 0.030 [A];
            attribute negFifteenVoltage : ElectricPotentialValue = -15 [V];
            attribute negFifteenCurrent : ElectricCurrentValue = 0.025 [A];
            attribute fiveVoltVoltage : ElectricPotentialValue = 5 [V];
            attribute fiveVoltCurrent : ElectricCurrentValue = 0.05 [A];
            attribute twelveVoltVoltage : ElectricPotentialValue = 12 [V];
            attribute twelveVoltCurrent : ElectricCurrentValue = 0.05 [A];
        }

        requirement def <'R-MECH-1'> DinRailMounting {
            doc
            /*
             * The unit mounts on a 35 mm DIN rail (TS35).
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute dinRailWidth : LengthValue = 35 [mm];
        }

        requirement def <'D-1'> SingleTransformerDecision {
            doc
            /*
             * Design decision / constraint: a single transformer, Myrra 45028,
             * rated 6 VA, primary 115/230 V, secondary 2 x 15 V at 200 mA.
             * It is not short-circuit-proof: a primary fuse is needed; the
             * owner checks the mains side. Consequence: the +24 V rail is
             * dropped. No derivation from 200 mA to the 25 mA rail current
             * is claimed.
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute ratedApparentPower = 6 [V*A];
            attribute lowPrimaryVoltage : ElectricPotentialValue = 115 [V];
            attribute highPrimaryVoltage : ElectricPotentialValue = 230 [V];
            attribute secondaryWindingCount = 2;
            attribute secondaryVoltage : ElectricPotentialValue = 15 [V];
            attribute secondaryCurrent : ElectricCurrentValue = 0.2 [A];
        }

        requirement def <'D-2'> PosFifteenBudgetDecision {
            doc
            /*
             * Decision D-2 (2026-11-30): the +15 V rail budget is raised from 25 mA to
             * 30 mA to cover the analog estimate (~14 mA) plus one occasional
             * 3-wire proximity sensor (e.g. Omron E2E, 13 mA max supply
             * current). The -15 V rail stays 25 mA; rails need not be
             * symmetric. A 4-20 mA loop is an analog INPUT signal into a
             * receiver, not a rail load.
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute posFifteenBudget : ElectricCurrentValue = 0.030 [A];
            attribute negFifteenBudget : ElectricCurrentValue = 0.025 [A];
            attribute sensorSupplyCurrentMax : ElectricCurrentValue = 0.013 [A];
        }

        requirement def <'R-NOISE-1'> NoiseRippleRegulation {
            doc
            /*
             * Accepted 2026-11-30.
             * Noise at most 100 uV RMS over 10 Hz to 100 kHz on the +15 V,
             * -15 V and +12 V rails. Ripple at most 1 mV peak-to-peak on all
             * rails. Output tolerance: +5 V within 2 percent, other rails
             * within 3 percent. Line regulation and load regulation each at
             * most 0.1 percent, from no load to full load, over
             * 110/220 V +/-10 percent input.
             */
            subject psu : Architecture::PowerSupplyUnit;
            attribute maxNoiseRms : ElectricPotentialValue = 0.0001 [V];
            attribute noiseBandLow : FrequencyValue = 10 [Hz];
            attribute noiseBandHigh : FrequencyValue = 100000 [Hz];
            attribute maxRipplePeakToPeak : ElectricPotentialValue = 0.001 [V];
            attribute fiveVoltTolerancePercent = 2.0;
            attribute otherRailTolerancePercent = 3.0;
            attribute maxLineRegulationPercent = 0.1;
            attribute maxLoadRegulationPercent = 0.1;
            attribute inputVariationPercent = 10.0;
        }

        requirement purpose : CleanLinearPowerPurpose;
        requirement acInput : SelectableAcInput;
        requirement dcRails : FixedDcRails;
        requirement dinMounting : DinRailMounting;
        requirement singleTransformer : SingleTransformerDecision;
        requirement noiseRipple : NoiseRippleRegulation;
        requirement posFifteenBudgetDecision : PosFifteenBudgetDecision;
    }

    package Design {
        doc
        /*
         * Component-level design per PCBA design brief v0.1 and decision
         * D-2. Part numbers marked TBD are open; every mains-side element
         * is OWNER-CHECK: mains safety, not approved.
         */
        private import ISQ::*;
        private import SI::*;

        port def MainsLinkPort {
            doc
            /*
             * Mains-side AC link inside the unit (line or neutral conductor,
             * or the transformer primary). Mains safety: OWNER-CHECK.
             */
        }

        port def SecondaryAcPort {
            doc
            /*
             * One end of a transformer secondary winding (low-voltage AC).
             */
        }

        port def RawDcPort {
            doc
            /*
             * Unregulated DC node (+RAW or -RAW) after the rectifier.
             */
        }

        port def GroundPort {
            doc
            /*
             * Ground reference connection (0 V, AGND, SGND or DGND).
             */
        }

        port def ProtectiveEarthPort {
            doc
            /*
             * Protective earth (PE). Kept separate from the secondary 0 V;
             * PE is not tied to secondary 0 V unless the owner decides.
             * OWNER-CHECK: mains safety, not approved.
             */
        }

        part def MainsInputTerminal {
            doc
            /*
             * X1 mains input terminal, 5.08 mm pitch pluggable, pins L, N, PE.
             * Separate PE terminal; Class I / Class II construction TBD.
             * Creepage and clearance values TBD by owner (reference only:
             * IEC 61010-1 basic clearance 1.5 mm, creepage 1.5 / 2.1 mm for
             * >150-300 V; choice of standard is the owner's).
             * OWNER-CHECK: mains safety, not approved.
             */
            attribute pinPitch : LengthValue = 5.08 [mm];
            port mainsIn : Architecture::AcMainsPort;
            port lineOut : MainsLinkPort;
            port neutralOut : MainsLinkPort;
            port protectiveEarth : ProtectiveEarthPort;
        }

        part def PrimaryFuse {
            doc
            /*
             * F1 primary fuse, suggested T 315 mA 250 V 5x20 mm time-lag
             * (example Littelfuse 0215.315MXP). Needed because the
             * transformer is not short-circuit-proof (D-1).
             * OWNER-CHECK: mains safety, not approved.
             */
            attribute ratedCurrent : ElectricCurrentValue = 0.315 [A];
            attribute ratedVoltage : ElectricPotentialValue = 250 [V];
            attribute bodyLength : LengthValue = 20 [mm];
            attribute bodyDiameter : LengthValue = 5 [mm];
            port lineIn : MainsLinkPort;
            port lineOut : MainsLinkPort;
        }

        part def VoltageSelectorSwitch {
            doc
            /*
             * S1 110/220 V selector, DPDT, 250 VAC, break-before-make; part
             * number TBD. Switches the two transformer primaries between
             * parallel (115 V) and series (230 V).
             * OWNER-CHECK: mains safety, not approved.
             */
            attribute ratedVoltage : ElectricPotentialValue = 250 [V];
            port lineIn : MainsLinkPort;
            port neutralIn : MainsLinkPort;
            port primaryOut : MainsLinkPort;
        }

        part def MovSuppressor {
            doc
            /*
             * Optional MOV, line to neutral, 275 VAC, placed after the fuse.
             * Not in the BOM.
             * OWNER-CHECK: mains safety, not approved.
             */
            attribute ratedVoltage : ElectricPotentialValue = 275 [V];
            port lineIn : MainsLinkPort;
            port neutralIn : MainsLinkPort;
        }

        part def SecondaryFuse {
            doc
            /*
             * Secondary fuse 200 mA per the transformer catalogue secondary
             * protection; part number TBD. OWNER-CHECK.
             */
            attribute ratedCurrent : ElectricCurrentValue = 0.2 [A];
            port acIn : SecondaryAcPort;
            port acOut : SecondaryAcPort;
        }

        part def RectifierDiode {
            doc
            /*
             * Vishay UF4004 ultrafast rectifier diode, 1 A, 400 V.
             */
            attribute ratedForwardCurrent : ElectricCurrentValue = 1 [A];
            attribute ratedReverseVoltage : ElectricPotentialValue = 400 [V];
        }

        part def CenterTapRectifier {
            doc
            /*
             * Four-diode full bridge (D1-D4, Vishay UF4004) on the 15-0-15
             * secondary, center tap = 0 V; full-wave +RAW and -RAW referred to
             * the center tap. Decision D-3 (2026-11-30).
             * Estimates (not measured): unregulated DC 27.5 V nominal at
             * light load, 30.3 V at +10 percent mains; at -10 percent mains
             * the secondary is 13.5 V RMS, ripple about 0.6 V peak-to-peak
             * with 2200 uF, valley about 17.7 V.
             * OWNER-CHECK (headroom risk): the 17.7 V valley ignores the
             * transformer source resistance under capacitor-input peak
             * currents. A rough circuit simulation (estimate, not measured)
             * gives +RAW about 18 V at nominal mains and about 15.5 V at
             * -10 percent mains, so U1 (+15 V) may drop out. Bench test:
             * 45028 + bridge + 2200 uF, 130 mA on +RAW and 25 mA on -RAW, at
             * 99 V and 198 V mains; pass if minimum +RAW >= about 15.5 V.
             */
            attribute rawNominalLightLoad : ElectricPotentialValue = 27.5 [V];
            attribute rawHighMains : ElectricPotentialValue = 30.3 [V];
            attribute secondaryRmsLowMains : ElectricPotentialValue = 13.5 [V];
            attribute ripplePeakToPeakLowMains : ElectricPotentialValue = 0.6 [V];
            attribute rawValleyLowMains : ElectricPotentialValue = 17.7 [V];
            port acA : SecondaryAcPort;
            port acB : SecondaryAcPort;
            port posRaw : RawDcPort;
            port negRaw : RawDcPort;
            part d1 : RectifierDiode;
            part d2 : RectifierDiode;
            part d3 : RectifierDiode;
            part d4 : RectifierDiode;
        }

        part def BulkCapacitorBank {
            doc
            /*
             * Bulk reservoir: starting value 2200 uF 50 V low-ESR
             * electrolytic (part number TBD) plus a 100 nF ceramic.
             */
            attribute bulkCapacitance : CapacitanceValue = 0.0022 [F];
            attribute bulkVoltageRating : ElectricPotentialValue = 50 [V];
            attribute ceramicCapacitance : CapacitanceValue = 0.0000001 [F];
            port rawNode : RawDcPort;
            port groundNode : GroundPort;
        }

        abstract part def LinearRegulator {
            doc
            /*
             * Low-noise linear regulator, package 20-VQFN 5x5 mm (RGW).
             * Dissipation values are estimates (nominal / +10 percent mains).
             */
            attribute outputVoltage : ElectricPotentialValue;
            attribute regulatorCurrent : ElectricCurrentValue;
            attribute dissipationNominal : PowerValue;
            attribute dissipationHighMains : PowerValue;
            port rawIn : RawDcPort;
            port regOut : Architecture::DcRailPort;
            port groundNode : GroundPort;
        }

        part def Tps7a4701Regulator :> LinearRegulator {
            doc
            /*
             * TI TPS7A4701 positive low-noise LDO, 20-VQFN 5x5 RGW.
             * Datasheet typical values (not guaranteed): noise 4 uV RMS
             * (10 Hz-100 kHz), dropout 216 mV at 0.5 A, line regulation
             * 0.092 percent, load regulation 0.3 percent (0-1 A), accuracy
             * +/-2.5 percent, RthetaJA 32.5 C/W (JEDEC).
             * OWNER-CHECK: the 0.1 percent load regulation of R-NOISE-1 is
             * not guaranteed by the typical 0.3 percent.
             */
            attribute noiseRmsTyp : ElectricPotentialValue = 0.000004 [V];
            attribute dropoutTyp : ElectricPotentialValue = 0.216 [V];
            attribute dropoutTestCurrent : ElectricCurrentValue = 0.5 [A];
            attribute lineRegulationTypPercent = 0.092;
            attribute loadRegulationTypPercent = 0.3;
            attribute accuracyTypPercent = 2.5;
            attribute thetaJaCelsiusPerWatt = 32.5;
        }

        part def Tps7a3301Regulator :> LinearRegulator {
            doc
            /*
             * TI TPS7A3301 negative low-noise LDO, 20-VQFN 5x5 RGW.
             * Datasheet typical (not guaranteed): noise 16 uV RMS.
             */
            attribute noiseRmsTyp : ElectricPotentialValue = 0.000016 [V];
        }

        part def StarGroundPoint {
            doc
            /*
             * Single star point joining the transformer center tap, the bulk
             * capacitor negatives and the regulator GNDs. AGND, SGND and DGND
             * each meet AGND only at this star point. PE stays separate
             * (OWNER-CHECK).
             */
            port starNode : GroundPort;
        }

        part def DcOutputTerminal {
            doc
            /*
             * X2 DC output terminal, 5.08 mm pitch pluggable, 7 pins:
             * 1 +15 V, 2 AGND, 3 -15 V, 4 +12 V, 5 SGND (sensor return),
             * 6 +5 V, 7 DGND.
             */
            attribute pinPitch : LengthValue = 5.08 [mm];
            attribute pinCount = 7;
            port pin1PosFifteen : Architecture::DcRailPort;
            port pin2Agnd : GroundPort;
            port pin3NegFifteen : Architecture::DcRailPort;
            port pin4PosTwelve : Architecture::DcRailPort;
            port pin5Sgnd : GroundPort;
            port pin6PosFive : Architecture::DcRailPort;
            port pin7Dgnd : GroundPort;
        }

        part def DinRailEnclosure {
            doc
            /*
             * Phoenix Contact ME 90 UT KMGY, item 2200279, lower part; mounts
             * on a TS35 35 mm DIN rail. Housing dissipation rating 8.4 W at
             * 40 C ambient. Upper part TBD.
             */
            attribute housingWidth : LengthValue = 90.4 [mm];
            attribute dinRailWidth : LengthValue = 35 [mm];
            attribute dissipationRating : PowerValue = 8.4 [W];
        }
    }

    package Architecture {
        private import ISQ::*;
        private import SI::*;

        port def AcMainsPort {
            doc
            /*
             * Mains AC input, 110 VAC or 220 VAC by selector switch (R-IN-1).
             * Mains safety: the owner checks.
             */
        }

        port def DcRailPort {
            doc
            /*
             * One fixed DC output rail (R-OUT-1).
             */
            attribute nominalVoltage : ElectricPotentialValue;
            attribute ratedCurrent : ElectricCurrentValue;
        }

        part def MainsTransformer {
            doc
            /*
             * Myrra 45028 (D-1): 6 VA, primary 2 x 115 V (series 230 V /
             * parallel 115 V), secondary 2 x 15 V 200 mA, no-load 2 x 20.2 V.
             * Wired 15-0-15: secondaries in series, midpoint = 0 V.
             * Not short-circuit-proof (primary fuse needed). 185 g,
             * 53 x 44 x 22 mm; needs mechanical support.
             * OWNER-CHECK: 15-0-15 polarity dots; mounting method.
             * Load estimates: + half 0.130 A (30 + 50 + 50 mA), - half
             * 0.025 A, about 2.3 VA against the 6 VA rating (DC currents).
             * OWNER-CHECK (RMS correction, estimate): with the
             * capacitor-input bridge each winding carries about 144 mA RMS,
             * about 4.3 VA of 6 VA; secondary fuses should be slow-blow.
             */
            attribute ratedApparentPower = 6 [V*A];
            attribute primaryWindingVoltage : ElectricPotentialValue = 115 [V];
            attribute secondaryWindingVoltage : ElectricPotentialValue = 15 [V];
            attribute secondaryNoLoadVoltage : ElectricPotentialValue = 20.2 [V];
            attribute secondaryRatedCurrent : ElectricCurrentValue = 0.2 [A];
            attribute mass : MassValue = 185 [g];
            attribute bodyLength : LengthValue = 53 [mm];
            attribute bodyWidth : LengthValue = 44 [mm];
            attribute bodyHeight : LengthValue = 22 [mm];
            attribute posHalfLoadCurrent : ElectricCurrentValue = 0.130 [A];
            attribute negHalfLoadCurrent : ElectricCurrentValue = 0.025 [A];
            attribute loadApparentPowerEstimate = 2.3 [V*A];
            port primaryIn : Design::MainsLinkPort;
            port secEndA : Design::SecondaryAcPort;
            port secEndB : Design::SecondaryAcPort;
            port centerTap : Design::GroundPort;
        }

        part def PowerSupplyUnit {
            doc
            /*
             * Linear (non-switching) DIN-rail DC power supply. Rails are
             * +15 V, -15 V, +5 V and +12 V only; no +24 V rail (D-1).
             * Regulator dissipation estimate: 2.59 W nominal, 3.01 W at
             * +10 percent mains (excludes transformer no-load loss).
             * OWNER-CHECK: certification boundary IEC 61010-1 vs IEC 62368-1.
             */
            attribute totalRegulatorDissipationNominal : PowerValue = 2.59 [W];
            attribute totalRegulatorDissipationHighMains : PowerValue = 3.01 [W];
            port acIn : AcMainsPort;
            port railPosFifteen : DcRailPort {
                attribute :>> nominalVoltage = 15 [V];
                attribute :>> ratedCurrent = 0.030 [A];
            }
            port railNegFifteen : DcRailPort {
                attribute :>> nominalVoltage = -15 [V];
                attribute :>> ratedCurrent = 0.025 [A];
            }
            port railFive : DcRailPort {
                attribute :>> nominalVoltage = 5 [V];
                attribute :>> ratedCurrent = 0.05 [A];
            }
            port railTwelve : DcRailPort {
                attribute :>> nominalVoltage = 12 [V];
                attribute :>> ratedCurrent = 0.05 [A];
            }

            part mainsTerminal : Design::MainsInputTerminal;
            part primaryFuse : Design::PrimaryFuse;
            part voltageSelector : Design::VoltageSelectorSwitch;
            part mov : Design::MovSuppressor [0..1];
            part transformer : MainsTransformer;
            part secFuseA : Design::SecondaryFuse;
            part secFuseB : Design::SecondaryFuse;
            part rectifier : Design::CenterTapRectifier;
            part bulkPos : Design::BulkCapacitorBank;
            part bulkNeg : Design::BulkCapacitorBank;
            part u1 : Design::Tps7a4701Regulator {
                doc
                /*
                 * U1 +15 V from +RAW. Also feeds U4 (+5 V). Estimates:
                 * rail load 30 mA, regulator current 80 mA (30 rail + 50
                 * cascaded +5 V), headroom at -10 percent mains about 2.7 V,
                 * dissipation 1.00 W nominal / 1.22 W at +10 percent mains.
                 */
                attribute :>> outputVoltage = 15 [V];
                attribute :>> regulatorCurrent = 0.080 [A];
                attribute :>> dissipationNominal = 1.00 [W];
                attribute :>> dissipationHighMains = 1.22 [W];
                attribute railLoadCurrent : ElectricCurrentValue = 0.030 [A];
                attribute headroomLowMains : ElectricPotentialValue = 2.7 [V];
            }
            part u2 : Design::Tps7a3301Regulator {
                doc
                /*
                 * U2 -15 V from -RAW. Estimates: 25 mA, dissipation 0.31 W
                 * nominal / 0.38 W at +10 percent mains.
                 */
                attribute :>> outputVoltage = -15 [V];
                attribute :>> regulatorCurrent = 0.025 [A];
                attribute :>> dissipationNominal = 0.31 [W];
                attribute :>> dissipationHighMains = 0.38 [W];
            }
            part u3 : Design::Tps7a4701Regulator {
                doc
                /*
                 * U3 +12 V from +RAW, in parallel with U1. Estimates: 50 mA,
                 * dissipation 0.78 W nominal / 0.91 W at +10 percent mains.
                 */
                attribute :>> outputVoltage = 12 [V];
                attribute :>> regulatorCurrent = 0.050 [A];
                attribute :>> dissipationNominal = 0.78 [W];
                attribute :>> dissipationHighMains = 0.91 [W];
            }
            part u4 : Design::Tps7a4701Regulator {
                doc
                /*
                 * U4 +5 V cascaded from the U1 output; TPS7A4701 (or
                 * TPS7A4700 ANY-OUT). Datasheet typical noise 4.67 uV RMS at
                 * +5 V. Estimates: 50 mA, dissipation 0.50 W nominal /
                 * 0.50 W at +10 percent mains.
                 * OWNER-CHECK: +5 V +/-2 percent (R-NOISE-1) vs typical
                 * accuracy +/-2.5 percent.
                 */
                attribute :>> outputVoltage = 5 [V];
                attribute :>> regulatorCurrent = 0.050 [A];
                attribute :>> dissipationNominal = 0.50 [W];
                attribute :>> dissipationHighMains = 0.50 [W];
                attribute fiveVoltNoiseRmsTyp : ElectricPotentialValue = 0.00000467 [V];
            }
            part starGround : Design::StarGroundPoint;
            part outputTerminal : Design::DcOutputTerminal;
            part enclosure : Design::DinRailEnclosure;

            bind acIn = mainsTerminal.mainsIn;
            connect mainsTerminal.lineOut to primaryFuse.lineIn;
            connect primaryFuse.lineOut to voltageSelector.lineIn;
            connect mainsTerminal.neutralOut to voltageSelector.neutralIn;
            connect primaryFuse.lineOut to mov.lineIn;
            connect mainsTerminal.neutralOut to mov.neutralIn;
            connect voltageSelector.primaryOut to transformer.primaryIn;

            connect transformer.secEndA to secFuseA.acIn;
            connect transformer.secEndB to secFuseB.acIn;
            connect secFuseA.acOut to rectifier.acA;
            connect secFuseB.acOut to rectifier.acB;
            connect transformer.centerTap to starGround.starNode;

            connect rectifier.posRaw to bulkPos.rawNode;
            connect rectifier.negRaw to bulkNeg.rawNode;
            connect bulkPos.groundNode to starGround.starNode;
            connect bulkNeg.groundNode to starGround.starNode;

            connect rectifier.posRaw to u1.rawIn;
            connect rectifier.posRaw to u3.rawIn;
            connect rectifier.negRaw to u2.rawIn;
            connect u1.regOut to u4.rawIn;
            connect u1.groundNode to starGround.starNode;
            connect u2.groundNode to starGround.starNode;
            connect u3.groundNode to starGround.starNode;
            connect u4.groundNode to starGround.starNode;

            connect u1.regOut to outputTerminal.pin1PosFifteen;
            connect u2.regOut to outputTerminal.pin3NegFifteen;
            connect u3.regOut to outputTerminal.pin4PosTwelve;
            connect u4.regOut to outputTerminal.pin6PosFive;
            connect outputTerminal.pin2Agnd to starGround.starNode;
            connect outputTerminal.pin5Sgnd to starGround.starNode;
            connect outputTerminal.pin7Dgnd to starGround.starNode;

            bind railPosFifteen = outputTerminal.pin1PosFifteen;
            bind railNegFifteen = outputTerminal.pin3NegFifteen;
            bind railTwelve = outputTerminal.pin4PosTwelve;
            bind railFive = outputTerminal.pin6PosFive;
        }

        part psu : PowerSupplyUnit;

        satisfy Requirements::purpose by psu;
        satisfy Requirements::acInput by psu;
        satisfy Requirements::dcRails by psu;
        satisfy Requirements::dinMounting by psu;
        satisfy Requirements::singleTransformer by psu;
        satisfy Requirements::noiseRipple by psu;
        satisfy Requirements::posFifteenBudgetDecision by psu;

        satisfy Requirements::acInput by psu.mainsTerminal;
        satisfy Requirements::acInput by psu.primaryFuse;
        satisfy Requirements::acInput by psu.voltageSelector;
        satisfy Requirements::singleTransformer by psu.transformer;
        satisfy Requirements::dcRails by psu.u1;
        satisfy Requirements::dcRails by psu.u2;
        satisfy Requirements::dcRails by psu.u3;
        satisfy Requirements::dcRails by psu.u4;
        satisfy Requirements::noiseRipple by psu.u1;
        satisfy Requirements::noiseRipple by psu.u2;
        satisfy Requirements::noiseRipple by psu.u3;
        satisfy Requirements::noiseRipple by psu.u4;
        satisfy Requirements::posFifteenBudgetDecision by psu.u1;
        satisfy Requirements::posFifteenBudgetDecision by psu.u2;
        satisfy Requirements::dinMounting by psu.enclosure;
    }
}
