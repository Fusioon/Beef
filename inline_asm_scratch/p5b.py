from rw import rw
rw('Backend/BeMCContext.h',[
("""	BeMCOperandKind_Phi,
	BeMCOperandKind_PreserveFlag
};
""","""	BeMCOperandKind_Phi,
	BeMCOperandKind_PreserveFlag,
	BeMCOperandKind_InlineAsm
};
"""),
("""		BeMCPreserveFlag mPreserveFlag;
	};

public:""","""		BeMCPreserveFlag mPreserveFlag;
		int mInlineAsmIdx;
	};

public:"""),
("""		operand.mPreserveFlag = preserveFlag;
		return operand;
	}
""","""		operand.mPreserveFlag = preserveFlag;
		return operand;
	}

	static BeMCOperand FromInlineAsm(int inlineAsmIdx)
	{
		BeMCOperand operand;
		operand.mKind = BeMCOperandKind_InlineAsm;
		operand.mInlineAsmIdx = inlineAsmIdx;
		return operand;
	}
"""),
("""	BeMCInstKind_RestoreVolatiles,
	BeMCInstKind_Unwind_PushReg,""","""	BeMCInstKind_RestoreVolatiles,
	BeMCInstKind_InlineAsmArg, // A variable that the following InlineAsm addresses directly
	BeMCInstKind_Unwind_PushReg,"""),
("""	BeMCInstKind_MFence,
	BeMCInstKind_Mov,""","""	BeMCInstKind_MFence,
	BeMCInstKind_InlineAsm,
	BeMCInstKind_Mov,"""),
("""	bool mIsRetVal;
	bool mForceMerge;""","""	bool mIsRetVal;
	bool mDisableRetVal; // Needs its own storage, so it can't share the address of the return value
	bool mForceMerge;"""),
("""		mIsRetVal = false;
		mFoundLastUse = false;""","""		mIsRetVal = false;
		mDisableRetVal = false;
		mFoundLastUse = false;"""),
("""// This class only processes one function per instantiation
""","""// An 'asm' block. Every operand has a fixed register before register allocation, so this becomes:
//   PreserveVolatiles <asm>
//   Mov <reg>, <operand> ..
//   InlineAsmArg &<variable>, <operandIdx> ..
//   InlineAsm <asm>
//   Mov <operand>, <reg> ..
//   RestoreVolatiles <asm>
// The operands on the other side of these MOVs are always in memory, so the order of them doesn't matter.
class BeMCInlineAsm
{
public:
	BeInlineAsmInst* mInst;
	Array<X64CPURegister> mTouchedRegs; // Everything that doesn't keep its value, as full registers. Nothing else can be live in these.
	// What replaces the placeholder of an operand. This is empty for an InlineAsmArg, we only know the location of that during emission.
	Array<String> mOperandTexts;
	Array<int> mOperandOffsets; // Added to the address of an InlineAsmArg
	Array<BeDbgLoc*> mLineLocs; // For every line of text, or NULL for lines without an instruction

public:
	bool Touches(X64CPURegister fullReg)
	{
		return mTouchedRegs.Contains(fullReg);
	}

	void AddTouched(X64CPURegister fullReg)
	{
		if ((fullReg != X64Reg_None) && (!mTouchedRegs.Contains(fullReg)))
			mTouchedRegs.Add(fullReg);
	}
};

// This class only processes one function per instantiation
"""),
("""	OwnedVector<BeMCPhi> mPhiAlloc;
""","""	OwnedVector<BeMCPhi> mPhiAlloc;
	OwnedVector<BeMCInlineAsm> mInlineAsms;
"""),
("""	bool mHasVAStart;
	int mCurLabelIdx;""","""	bool mHasVAStart;
	bool mHasInlineAsm;
	int mCurLabelIdx;"""),
("""	void CreateMemSet(const BeMCOperand& addr,""","""	void CreateInlineAsm(BeInlineAsmInst* inst);
	bool AreFlagsStomped(BeValue* value, BeBlock* useBlock, int useInstIdx);
	void CreateMemSet(const BeMCOperand& addr,"""),
("""	bool IsXMMReg(X64CPURegister reg);
""","""	bool IsPreservingReg(BeMCInst* inst, X64CPURegister reg);
	bool IsXMMReg(X64CPURegister reg);
"""),
("""	void EmitAggMov(const BeMCOperand& dest, const BeMCOperand& src);
""","""	void EmitAggMov(const BeMCOperand& dest, const BeMCOperand& src);
	void EmitInlineAsm(BeMCInst* inst, Array<String>& argTexts, int funcCodePos);
"""),
])
C='Backend/BeMCContext.cpp'
rw(C,[
('#include "../Compiler/BfIRCodeGen.h"\n','#include "../Compiler/BfIRCodeGen.h"\n#include "../Compiler/BfInlineAsm.h"\n'),
('	"RestoreVolatiles",\n','	"RestoreVolatiles",\n	"InlineAsmArg",\n'),
('	"MFence",\n','	"MFence",\n	"InlineAsm",\n'),
("""							node->AdjustRegCost(inst->mArg0.mReg, preserveCost);
						}
""","""							node->AdjustRegCost(inst->mArg0.mReg, preserveCost);
						}
						else if (inst->mArg0.mKind == BeMCOperandKind_InlineAsm)
						{
							for (auto reg : mContext->mInlineAsms[inst->mArg0.mInlineAsmIdx]->mTouchedRegs)
								node->AdjustRegCost(reg, preserveCost);
						}
"""),
("""	mHasVAStart = false;
	mInsertInstIdxRef""","""	mHasVAStart = false;
	mHasInlineAsm = false;
	mInsertInstIdxRef"""),
("""			return "PreserveFlag:NoReturn";
	}
""","""			return "PreserveFlag:NoReturn";
	}
	if (operand.mKind == BeMCOperandKind_InlineAsm)
	{
		String str = StrFormat("asm%d(", operand.mInlineAsmIdx);
		auto mcInlineAsm = mInlineAsms[operand.mInlineAsmIdx];
		for (int regIdx = 0; regIdx < (int)mcInlineAsm->mTouchedRegs.size(); regIdx++)
		{
			if (regIdx > 0)
				str += " ";
			str += X64CPURegisters::GetRegisterName((int)mcInlineAsm->mTouchedRegs[regIdx]);
		}
		str += ")";
		return str;
	}
"""),
("""	regRemaps.Add(from, to);
}
""","""	if (vregInfoFrom->mDisableRetVal)
		vregInfoTo->mDisableRetVal = true;
	regRemaps.Add(from, to);
}
"""),
("""bool BeMCContext::IsXMMReg(X64CPURegister reg)
{""","""// Whether a PreserveVolatiles or RestoreVolatiles applies to a register
bool BeMCContext::IsPreservingReg(BeMCInst* inst, X64CPURegister reg)
{
	if (reg == X64Reg_None)
		return false;
	if (inst->mArg0.IsNativeReg())
		return inst->mArg0.mReg == GetFullRegister(reg);
	if (inst->mArg0.mKind == BeMCOperandKind_InlineAsm)
		return mInlineAsms[inst->mArg0.mInlineAsmIdx]->Touches(GetFullRegister(reg));
	return IsVolatileReg(reg);
}

bool BeMCContext::IsXMMReg(X64CPURegister reg)
{"""),
("""		if (inst->IsMov())
		{
			// This is also an address-taking operation, OR it's just a usage of an explicitly-undefined value
			if (inst->mArg1.IsVRegAny())
""","""		if (inst->mKind == BeMCInstKind_InlineAsmArg)
		{
			// Same for an asm block that accesses a local variable
			auto argVRegInfo = GetVRegInfo(inst->mArg0);
			if ((argVRegInfo->mDbgVariable != NULL) && (!mVRegInitializedContext.IsSet(vregsInitialized, inst->mArg0.mVRegIdx)))
				argVRegInfo->mHasAmbiguousInitialization = true;
		}

		if (inst->IsMov())
		{
			// This is also an address-taking operation, OR it's just a usage of an explicitly-undefined value
			if (inst->mArg1.IsVRegAny())
"""),
("""		// Anything can happen during a call...
		if (checkInst->mKind == BeMCInstKind_Call)
""","""		// Anything can happen during a call...
		if ((checkInst->mKind == BeMCInstKind_Call) || (checkInst->mKind == BeMCInstKind_InlineAsm))
"""),
("""			if ((inst->mKind == BeMCInstKind_Call) || (inst->mKind == BeMCInstKind_MemCpy) || (inst->mKind == BeMCInstKind_MemSet))
			{
				// Don't merge""","""			if ((inst->mKind == BeMCInstKind_Call) || (inst->mKind == BeMCInstKind_MemCpy) || (inst->mKind == BeMCInstKind_MemSet) ||
				(inst->mKind == BeMCInstKind_InlineAsm))
			{
				// Don't merge"""),
("""					if (checkInst->mKind == BeMCInstKind_Call) // Anything can happen during a call
""","""					if ((checkInst->mKind == BeMCInstKind_Call) || (checkInst->mKind == BeMCInstKind_InlineAsm)) // Anything can happen during a call
"""),
("""						(!destRelTo->mIsExpr) && (!srcRelTo->mIsExpr))
""","""						(!destRelTo->mIsExpr) && (!srcRelTo->mIsExpr) && (!srcRelTo->mDisableRetVal))
"""),
("""					if ((vregInfoCheck->mForceMem) && (!vregInfoDest->mForceMem))
						continue;
""","""					if ((vregInfoCheck->mForceMem) && (!vregInfoDest->mForceMem))
						continue;
					if (((vregInfoDest->mIsRetVal) && (vregInfoCheck->mDisableRetVal)) || ((vregInfoCheck->mIsRetVal) && (vregInfoDest->mDisableRetVal)))
						continue;
"""),
("""						// Do we specify a particular reg, or just all volatiles?
						if ((inst->mArg0.IsNativeReg()) && (inst->mArg0.mReg != vregFullRegister))
							continue;
""","""						// Do we specify particular regs, or just all volatiles?
						bool isSpecific = (inst->mArg0.IsNativeReg()) || (inst->mArg0.mKind == BeMCOperandKind_InlineAsm);
						if ((isSpecific) && (!IsPreservingReg(inst, vregFullRegister)))
							continue;
"""),
("""						if ((inst->mArg0.IsNativeReg()) || (IsVolatileReg(vregInfo->mReg)))
						{""","""						if ((isSpecific) || (IsVolatileReg(vregInfo->mReg)))
						{"""),
("""					if (inst->mArg0.IsNativeReg())
						savingSpecificReg = true;
					else
						BF_ASSERT""","""					if (inst->mArg0.IsNativeReg())
						savingSpecificReg = true;
					else if (inst->mArg0.mKind == BeMCOperandKind_InlineAsm)
					{
						savingSpecificReg = true;
						// This makes the function preserve the registers which its caller expects to be preserved
						for (auto reg : mInlineAsms[inst->mArg0.mInlineAsmIdx]->mTouchedRegs)
							mUsedRegs.Add(reg);
					}
					else
						BF_ASSERT"""),
("""			case BeMCInstKind_PreserveVolatiles:
			{
				for (int vregIdx : *inst->mLiveness)
				{
					if (vregIdx >= mLivenessContext.mNumItems)
						continue;

					auto vregInfo = mVRegInfo[vregIdx];
					if ((inst->mArg0.IsNativeReg()) && (inst->mArg0.mReg != vregInfo->mReg))
						continue;
""","""			case BeMCInstKind_PreserveVolatiles:
			{
				for (int vregIdx : *inst->mLiveness)
				{
					if (vregIdx >= mLivenessContext.mNumItems)
						continue;

					auto vregInfo = mVRegInfo[vregIdx];
					if (!IsPreservingReg(inst, vregInfo->mReg))
						continue;
"""),
("""			case BeMCInstKind_RestoreVolatiles:
			{
				for (int vregIdx : *inst->mLiveness)
				{
					if (vregIdx >= mLivenessContext.mNumItems)
						continue;

					auto vregInfo = mVRegInfo[vregIdx];
					if ((inst->mArg0.IsNativeReg()) && (inst->mArg0.mReg != vregInfo->mReg))
						continue;
""","""			case BeMCInstKind_RestoreVolatiles:
			{
				for (int vregIdx : *inst->mLiveness)
				{
					if (vregIdx >= mLivenessContext.mNumItems)
						continue;

					auto vregInfo = mVRegInfo[vregIdx];
					if (!IsPreservingReg(inst, vregInfo->mReg))
						continue;
"""),
("""				Emit(0x0F); Emit(0xAE); Emit(0xF0);
				break;
""","""				Emit(0x0F); Emit(0xAE); Emit(0xF0);
				break;
			case BeMCInstKind_InlineAsmArg:
			{
				// The InlineAsm always directly follows its arguments
				BeRMParamsInfo rmInfo;
				GetRMParams(inst->mArg0, rmInfo);
				int operandIdx = (int)inst->mArg1.mImmediate;
				while (inlineAsmArgs.size() <= operandIdx)
					inlineAsmArgs.Add("");
				if ((rmInfo.mMode == BeMCRMMode_Direct) && (rmInfo.mRegB == X64Reg_None) && (rmInfo.mBScale == 1) &&
					((rmInfo.mRegA == X64Reg_RSP) || (rmInfo.mRegA == X64Reg_RBP)))
					inlineAsmArgs[operandIdx] = StrFormat("%s%+d", (rmInfo.mRegA == X64Reg_RBP) ? "rbp" : "rsp", rmInfo.mDisp);
				else
					SoftFail("Unable to address a variable that is used by inline assembly", inst->mDbgLoc);
			}
			break;
			case BeMCInstKind_InlineAsm:
				EmitInlineAsm(inst, inlineAsmArgs, funcCodePos);
				inlineAsmArgs.Clear();
				break;
"""),
("""	Array<BeDbgVariable*> deferredGapEnds;
""","""	Array<BeDbgVariable*> deferredGapEnds;
	Array<String> inlineAsmArgs; // Frame addresses, by operand index
"""),
("""			case BeMemSetInst::TypeId:
			{
				//mMaxCallParamCount = BF_MAX(mMaxCallParamCount, 4);
			}
			break;
			default:""","""			case BeMemSetInst::TypeId:
			{
				//mMaxCallParamCount = BF_MAX(mMaxCallParamCount, 4);
			}
			break;
			case BeInlineAsmInst::TypeId:
			{
				auto castedInst = (BeInlineAsmInst*)inst;
				mHasInlineAsm = true;
				// The stack pointer moves within the block, so locals can't be relative to that. This also makes sure we have an aligned
				//  stack when we don't call anything ourselves.
				if ((castedInst->mInlineAsm.mFlags & BfIRInlineAsmFlags_UsesStack) != 0)
					mUseBP = true;
				inHeadAlloca = false;
			}
			break;
			default:"""),
("""				auto castedInst = (BeInlineAsmInst*)inst;
				SoftFail(StrFormat("Inline assembly is not yet supported by the Beef backend%s", castedInst->mInlineAsm.mLocation.c_str()));
""","""				CreateInlineAsm((BeInlineAsmInst*)inst);
"""),
("""				auto testVal = GetOperand(castedInst->mCond, true);
				auto trueBlock""","""				auto testVal = GetOperand(castedInst->mCond, !AreFlagsStomped(castedInst->mCond, beBlock, instIdx));
				auto trueBlock"""),
("""						auto blockFrom = GetOperand(phiIncoming->mBlock).mBlock;;
						int insertIdx = blockFrom->mInstructions.size() - 1;
""","""						auto blockFrom = GetOperand(phiIncoming->mBlock).mBlock;;
						int insertIdx = blockFrom->mInstructions.size() - 1;
						bool flagsStomped = AreFlagsStomped(phiIncoming->mValue, phiIncoming->mBlock, (int)phiIncoming->mBlock->mInstructions.size());
						if (flagsStomped)
						{
							// This can require actual instructions, so don't separate a branch from its compare
							while ((insertIdx > 0) && ((blockFrom->mInstructions[insertIdx - 1]->mKind == BeMCInstKind_CondBr) ||
								(blockFrom->mInstructions[insertIdx - 1]->mKind == BeMCInstKind_Cmp) ||
								(blockFrom->mInstructions[insertIdx - 1]->mKind == BeMCInstKind_Test)))
								insertIdx--;
						}
"""),
("""						phiVal.mValue = GetOperand(phiIncoming->mValue, true);
						if (phiVal""","""						phiVal.mValue = GetOperand(phiIncoming->mValue, !flagsStomped);
						if (phiVal"""),
("""void BeMCContext::CreateMemSet(const BeMCOperand& targetAddr,""","""// 'Meta' operands (for comparisons and PHIs of those) assume that the flags are still intact when we branch on them, but an asm block
//  always changes the flags. This returns whether the operand needs to become an actual value.
bool BeMCContext::AreFlagsStomped(BeValue* value, BeBlock* useBlock, int useInstIdx)
{
	if ((!mHasInlineAsm) || (BeValueDynCast<BeInst>(value) == NULL))
		return false;

	for (int instIdx = useInstIdx - 1; instIdx >= 0; instIdx--)
	{
		auto inst = useBlock->mInstructions[instIdx];
		if (inst->GetTypeId() == BeInlineAsmInst::TypeId)
			return true;
		if (inst == value)
		{
			auto notInst = BeValueDynCast<BeNotInst>(value);
			if (notInst == NULL)
				return false;
			value = notInst->mValue;
		}
	}
	return true;
}

void BeMCContext::CreateInlineAsm(BeInlineAsmInst* inst)
{
	auto& inlineAsm = inst->mInlineAsm;
	auto asmTarget = BfAsmTarget::Get(BfMachineType_x64);
	if (asmTarget == NULL)
	{
		SoftFail(StrFormat("Inline assembly is not supported%s", inlineAsm.mLocation.c_str()));
		return;
	}

	auto _GetFullRegister = [&](const StringImpl& name)
		{
			static const X64CPURegister intRegs[] = { X64Reg_RAX, X64Reg_RCX, X64Reg_RDX, X64Reg_RBX, X64Reg_RSP, X64Reg_RBP, X64Reg_RSI, X64Reg_RDI,
				X64Reg_R8, X64Reg_R9, X64Reg_R10, X64Reg_R11, X64Reg_R12, X64Reg_R13, X64Reg_R14, X64Reg_R15 };

			auto asmReg = asmTarget->FindRegister(name);
			if (asmReg == NULL)
				return X64Reg_None;
			asmReg = asmReg->mFullRegister;
			if (asmReg->mEncoding >= 16)
				return X64Reg_None;
			switch (asmReg->mClass)
			{
			case BfAsmRegClass_GPR:
				return intRegs[asmReg->mEncoding];
			case BfAsmRegClass_XMM:
			case BfAsmRegClass_YMM:
			case BfAsmRegClass_ZMM:
				return (X64CPURegister)(X64Reg_M128_XMM0 + asmReg->mEncoding);
			default:
				// We never use x87, MMX, or mask registers for anything, so nothing of ours can be in there
				return X64Reg_None;
			}
		};

	int inlineAsmIdx = (int)mInlineAsms.size();
	auto mcInlineAsm = mInlineAsms.Alloc();
	mcInlineAsm->mInst = inst;
	for (auto& clobber : inlineAsm.mClobbers)
		mcInlineAsm->AddTouched(_GetFullRegister(clobber));

	struct Operand
	{
		X64CPURegister mReg; // Full register
		int mByteSize;
		BeMCOperand mSlot; // In memory, except for constant inputs
		BeMCOperand mAddr; // Where to store an output
		bool mIsArg; // mSlot is the variable itself
	};
	Array<Operand> mcOperands;

	// The registers for the addresses. Go through the ones with a restriction first.
	Array<X64CPURegister> addrRegs;
	Array<String> freeRegs = inlineAsm.mFreeRegisters;
	auto _AllocAddrReg = [&](bool noRex, String& outName)
		{
			for (int regIdx = 0; regIdx < (int)freeRegs.size(); regIdx++)
			{
				auto reg = _GetFullRegister(freeRegs[regIdx]);
				if ((reg == X64Reg_None) || ((noRex) && (reg >= X64Reg_R8)))
					continue;
				outName = freeRegs[regIdx];
				freeRegs.RemoveAt(regIdx);
				return reg;
			}
			return X64Reg_None;
		};

	auto _GetVariable = [&](const BeMCOperand& mcAddr, BeMCOperand& outVariable, int& outOffset)
		{
			outOffset = 0;
			BeMCOperand checkAddr = mcAddr;
			while (checkAddr.IsVRegAny())
			{
				auto vregInfo = GetVRegInfo(checkAddr);
				if (checkAddr.mKind == BeMCOperandKind_VRegAddr)
				{
					if (!vregInfo->mIsExpr)
					{
						outVariable = checkAddr;
						return !vregInfo->mIsRetVal;
					}
					if ((!vregInfo->IsDirectRelTo()) || (!vregInfo->mRelTo.IsVReg()))
						return false;
					checkAddr = BeMCOperand::FromVRegAddr(vregInfo->mRelTo.mVRegIdx);
				}
				else if (checkAddr.mKind == BeMCOperandKind_VReg)
				{
					if ((!vregInfo->mIsExpr) || (vregInfo->mRelOffsetScale != 1))
						return false;
					if (vregInfo->mRelOffset)
					{
						if ((!vregInfo->mRelOffset.IsImmediateInt()) || (vregInfo->mRelOffset.mKind == BeMCOperandKind_Immediate_HomeSize))
							return false;
						outOffset += (int)vregInfo->mRelOffset.mImmediate;
					}
					checkAddr = vregInfo->mRelTo;
				}
				else
					return false;
			}
			return false;
		};

	// Everything gets evaluated and copied to memory first, since loading one register can't be allowed to change the value for another
	auto _CreateSlot = [&](BeType* type)
		{
			auto slot = AllocVirtualReg(type);
			GetVRegInfo(slot)->mForceMem = true;
			CreateDefineVReg(slot);
			return slot;
		};

	mcInlineAsm->mOperandTexts.Resize(inst->mOperands.size());
	mcInlineAsm->mOperandOffsets.Resize(inst->mOperands.size());
	mcOperands.Resize(inst->mOperands.size());
	for (int pass = 0; pass < 2; pass++)
	{
		for (int operandIdx = 0; operandIdx < (int)inst->mOperands.size(); operandIdx++)
		{
			auto& operand = inst->mOperands[operandIdx];
			auto& mcOperand = mcOperands[operandIdx];
			auto& operandText = mcInlineAsm->mOperandTexts[operandIdx];

			bool noRex = (operand.mFlags & BfIRInlineAsmOperandFlags_NoRex) != 0;
			if (noRex != (pass == 0))
				continue;

			mcOperand.mIsArg = false;
			if (operand.mKind == BfIRInlineAsmOperandKind_Mem)
			{
				mcOperand.mReg = X64Reg_None;
				mcOperand.mByteSize = 8;

				auto mcAddr = GetOperand(operand.mAddr, false, false, true);
				if (_GetVariable(mcAddr, mcOperand.mSlot, mcInlineAsm->mOperandOffsets[operandIdx]))
				{
					auto vregInfo = GetVRegInfo(mcOperand.mSlot);
					vregInfo->mForceMem = true;
					vregInfo->mDisableRetVal = true;
					CheckForce(vregInfo);
					mcOperand.mIsArg = true;
					continue;
				}

				mcAddr = GetOperand(operand.mAddr);
				mcOperand.mReg = _AllocAddrReg(noRex, operandText);
				if (mcOperand.mReg == X64Reg_None)
				{
					SoftFail(StrFormat("Not enough free registers for the addresses of the variables that are used by inline assembly%s",
						inlineAsm.mLocation.c_str()));
					return;
				}
				operandText = "[" + operandText + "]";
				mcOperand.mSlot = _CreateSlot(mNativeIntType);
				AllocInst(BeMCInstKind_Mov, mcOperand.mSlot, mcAddr);
				mcInlineAsm->AddTouched(mcOperand.mReg);
				continue;
			}

			bool isFloat = operand.mRegClass == BfIRInlineAsmRegClass_XMM;
			operandText = (!operand.mRegister.IsEmpty()) ? operand.mRegister : operand.mSuggestedRegister;
			mcOperand.mReg = _GetFullRegister(operandText);
			mcOperand.mByteSize = operand.mBitSize / 8;
			if ((mcOperand.mReg == X64Reg_None) || (IsXMMReg(mcOperand.mReg) != isFloat))
			{
				SoftFail(StrFormat("Invalid register '%s' in inline assembly%s", operandText.c_str(), inlineAsm.mLocation.c_str()));
				return;
			}
			mcInlineAsm->AddTouched(mcOperand.mReg);

			if (operand.mAddr != NULL)
				mcOperand.mAddr = GetOperand(operand.mAddr, false, false, true);

			BeMCOperand mcValue;
			if (operand.mValue != NULL)
				mcValue = GetOperand(operand.mValue);
			if ((operand.mKind == BfIRInlineAsmOperandKind_In) && (!isFloat))
			{
				if (mcValue.mKind == BeMCOperandKind_Immediate_Null)
				{
					mcOperand.mSlot = BeMCOperand::FromImmediate(0);
					continue;
				}
				if ((mcValue.mKind >= BeMCOperandKind_Immediate_i8) && (mcValue.mKind <= BeMCOperandKind_Immediate_i64))
				{
					mcOperand.mSlot = BeMCOperand::FromImmediate(mcValue.mImmediate);
					continue;
				}
			}

			BeTypeCode typeCode;
			if (isFloat)
				typeCode = (operand.mBitSize == 32) ? BeTypeCode_Float : BeTypeCode_Double;
			else
			{
				typeCode = (operand.mBitSize == 8) ? BeTypeCode_Int8 : (operand.mBitSize == 16) ? BeTypeCode_Int16 :
					(operand.mBitSize == 32) ? BeTypeCode_Int32 : BeTypeCode_Int64;
			}
			mcOperand.mSlot = _CreateSlot(mModule->mContext->GetPrimitiveType(typeCode));
			if (mcValue)
				AllocInst(BeMCInstKind_Mov, mcOperand.mSlot, mcValue);
		}
	}

	// Every instruction can be stepped to. The code before the first instruction belongs to the statement, and the code after the last
	//  one belongs to the last one so that the outputs are visible after stepping over that.
	auto stmtDbgLoc = mCurDbgLoc;
	BeDbgLoc* firstLineLoc = NULL;
	BeDbgLoc* lastLineLoc = NULL;
	int textPos = 0;
	for (auto& line : inlineAsm.mLines)
	{
		int lineEnd = (int)inlineAsm.mText.IndexOf('\\n', textPos);
		if (lineEnd == -1)
			lineEnd = (int)inlineAsm.mText.length();
		bool isLabel = (lineEnd > textPos) && (inlineAsm.mText[lineEnd - 1] == ':');
		textPos = lineEnd + 1;

		BeDbgLoc* lineLoc = NULL;
		if ((!isLabel) && (stmtDbgLoc != NULL))
		{
			lineLoc = mModule->DupDebugLocation(stmtDbgLoc);
			lineLoc->mLine = line.mLine;
			if (stmtDbgLoc->mColumn != -1)
				lineLoc->mColumn = line.mColumn;
			if (firstLineLoc == NULL)
				firstLineLoc = lineLoc;
			lastLineLoc = lineLoc;
		}
		mcInlineAsm->mLineLocs.Add(lineLoc);
	}

	auto mcAsmOperand = BeMCOperand::FromInlineAsm(inlineAsmIdx);
	AllocInst(BeMCInstKind_PreserveVolatiles, mcAsmOperand);
	for (int operandIdx = 0; operandIdx < (int)inst->mOperands.size(); operandIdx++)
	{
		auto& operand = inst->mOperands[operandIdx];
		auto& mcOperand = mcOperands[operandIdx];
		if ((mcOperand.mIsArg) || (operand.mKind == BfIRInlineAsmOperandKind_Out))
			continue;

		auto sizedReg = BeMCOperand::FromReg(ResizeRegister(mcOperand.mReg, mcOperand.mByteSize));
		auto reg32 = BeMCOperand::FromReg(ResizeRegister(mcOperand.mReg, 4));
		if (mcOperand.mSlot.IsImmediate())
		{
			// Smaller values get zero-extended to 32 bits
			int64 value = mcOperand.mSlot.mImmediate;
			if (mcOperand.mByteSize == 8)
			{
				AllocInst(BeMCInstKind_Mov, sizedReg, BeMCOperand::FromImmediate(value));
				continue;
			}
			BeMCOperand mcImmediate;
			mcImmediate.mKind = BeMCOperandKind_Immediate_i32;
			mcImmediate.mImmediate = (mcOperand.mByteSize == 1) ? (uint8)value : (mcOperand.mByteSize == 2) ? (uint16)value : (int32)value;
			AllocInst(BeMCInstKind_Mov, reg32, mcImmediate);
			continue;
		}

		if (mcOperand.mByteSize < 4)
		{
			BeMCOperand mcZero;
			mcZero.mKind = BeMCOperandKind_Immediate_i32;
			mcZero.mImmediate = 0;
			AllocInst(BeMCInstKind_Mov, reg32, mcZero);
		}
		AllocInst(BeMCInstKind_Mov, sizedReg, mcOperand.mSlot);
	}
	for (int operandIdx = 0; operandIdx < (int)inst->mOperands.size(); operandIdx++)
	{
		if (mcOperands[operandIdx].mIsArg)
			AllocInst(BeMCInstKind_InlineAsmArg, mcOperands[operandIdx].mSlot, BeMCOperand::FromImmediate(operandIdx));
	}

	if (firstLineLoc != NULL)
		mCurDbgLoc = firstLineLoc;
	AllocInst(BeMCInstKind_InlineAsm, mcAsmOperand);
	if (lastLineLoc != NULL)
		mCurDbgLoc = lastLineLoc;

	for (int operandIdx = 0; operandIdx < (int)inst->mOperands.size(); operandIdx++)
	{
		auto& mcOperand = mcOperands[operandIdx];
		if (mcOperand.mAddr)
			AllocInst(BeMCInstKind_Mov, mcOperand.mSlot, BeMCOperand::FromReg(ResizeRegister(mcOperand.mReg, mcOperand.mByteSize)));
	}
	AllocInst(BeMCInstKind_RestoreVolatiles, mcAsmOperand);
	for (int operandIdx = 0; operandIdx < (int)inst->mOperands.size(); operandIdx++)
	{
		auto& mcOperand = mcOperands[operandIdx];
		if (mcOperand.mAddr)
			CreateStore(BeMCInstKind_Mov, mcOperand.mSlot, mcOperand.mAddr);
	}
	mCurDbgLoc = stmtDbgLoc;
}

void BeMCContext::CreateMemSet(const BeMCOperand& targetAddr,"""),
("""void BeMCContext::DoCodeEmission()
{""","""// 'argTexts' has the base address of every operand that is an InlineAsmArg
void BeMCContext::EmitInlineAsm(BeMCInst* inst, Array<String>& argTexts, int funcCodePos)
{
	auto mcInlineAsm = mInlineAsms[inst->mArg0.mInlineAsmIdx];
	auto& inlineAsm = mcInlineAsm->mInst->mInlineAsm;

	String text;
	bool hasAllOperands = true;
	inlineAsm.ExpandText(text, [&](int operandIdx, StringImpl& outText)
		{
			if (!mcInlineAsm->mOperandTexts[operandIdx].IsEmpty())
				outText += mcInlineAsm->mOperandTexts[operandIdx];
			else if ((operandIdx < (int)argTexts.size()) && (!argTexts[operandIdx].IsEmpty()))
				outText += StrFormat("[%s%+d]", argTexts[operandIdx].c_str(), mcInlineAsm->mOperandOffsets[operandIdx]);
			else
				hasAllOperands = false;
		},
		[&](int labelIdx, StringImpl& outText)
		{
			outText += StrFormat("bfasm_%d", labelIdx);
		});
	if (!hasAllOperands)
	{
		SoftFail(StrFormat("Missing operand for inline assembly%s", inlineAsm.mLocation.c_str()));
		return;
	}

	Array<uint8> code;
	Array<int> lineOffsets;
	String error;
	if (!BfAsmTarget::Get(BfMachineType_x64)->Assemble(text, code, &lineOffsets, error))
	{
		SoftFail(StrFormat("Invalid inline assembly: %s%s", error.c_str(), inlineAsm.mLocation.c_str()));
		return;
	}
	if (code.IsEmpty())
		return;
	mOut.Write(&code[0], (int)code.size());

	if ((mDbgFunction == NULL) || (inst->mDbgLoc == NULL))
		return;

	int lineCount = BF_MIN((int)lineOffsets.size(), (int)mcInlineAsm->mLineLocs.size());
	for (int lineIdx = 0; lineIdx < lineCount; lineIdx++)
	{
		auto lineLoc = mcInlineAsm->mLineLocs[lineIdx];
		// The caller already handled the first one
		if ((lineLoc == NULL) || (lineLoc == mCurDbgLoc))
			continue;
		mCurDbgLoc = lineLoc;

		BeDbgCodeEmission codeEmission;
		codeEmission.mDbgLoc = lineLoc;
		codeEmission.mPos = funcCodePos + lineOffsets[lineIdx];
		mDbgFunction->mEmissions.push_back(codeEmission);
	}
}

void BeMCContext::DoCodeEmission()
{"""),
])
