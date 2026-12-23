// DELIVERABLE: transaction.js
// Run in mongosh. Assumes BankDB.accounts documents:
// { account_id: 101, status: "Active", balance: 5000 }
const session = db.getMongo().startSession();

try {
  const bankDB = session.getDatabase("BankDB");
  session.startTransaction();

  const debit = bankDB.accounts.updateOne(
    { account_id: 101, status: "Active", balance: { $gte: 1000 } },
    { $inc: { balance: -1000 } }
  );

  if (debit.matchedCount !== 1 || debit.modifiedCount !== 1) {
    throw new Error("Source account missing, inactive, or insufficient balance");
  }

  const credit = bankDB.accounts.updateOne(
    { account_id: 102, status: "Active" },
    { $inc: { balance: 1000 } }
  );

  if (credit.matchedCount !== 1 || credit.modifiedCount !== 1) {
    throw new Error("Destination account missing or inactive");
  }

  session.commitTransaction();
  print("Transfer committed");
} catch (e) {
  session.abortTransaction();
  print("Transfer aborted: " + e.message);
} finally {
  session.endSession();
}
