# starting with _ =protected member = mean for internal use only
# starting with __ = Private

class Bank_Account:
    def __init__(self, balance)-> None:
        self.__balance =balance

    def deposit(self,amount):
        self.__balance += amount

    def workout(self,decrease):
        self.__balance = self.__balance - decrease

    def get_balance(self):      #getter function
        return self.__balance

account = Bank_Account(10000)
account.workout(4000)
account.deposit(1000)
account.__balance = 5000 # simentically not correct 

print(account.get_balance())