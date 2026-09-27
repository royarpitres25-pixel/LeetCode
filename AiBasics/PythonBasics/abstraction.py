from typing import override
from abc import ABC, abstractmethod


#Abstract class
# it is a class so it will behave like a class 
# we cannot create an object of abstract class
# an abstract class can contain non-abstract as well as abstract methods
# an abstract function is a function that is mandatory to be overridden in the child of the abstrct class
# an abstract function has no function body, it only contains arguments

# why ?
# it is done to protect the internal implementation 

class Engine(ABC):
    @abstractmethod
    def start(self):
        pass

    @abstractmethod
    def stop(self):
        print ("engine stopped")


class PEengine(Engine):
    @override
    def start(self):
        print("starting petrol engine")
        #  some code how engine is working 
        print("petrol engine started")

    @override
    def stop(self):
        print("stopping petrol engine")
        #  some code how engine is working 
        print("petrol engine stopped")

class EEengine(Engine):
    @override
    def start(self):
        print("starting electric engine")
        #  some code how engine is working 
        print("electric engine started")

    @override
    def stop(self):
        print("stopping electric engine")
        #  some code how engine is working 
        print("electric engine stopped")


class Windsor:
    def __init__(self):
        self.engine = EEengine()

    def start_car(self):
        self.engine.start()

    def stop_car(self):
        self.engine.stop()

class Slavia:
    def __init__(self):
        self.engine = PEengine()

    def start_car(self):
        self.engine.start()

    def stop_car(self):
        self.engine.stop()

windsor_obj = Windsor()
windsor_obj.start_car()
windsor_obj.stop_car()

print ("******************")

slavia_obj = Slavia()
slavia_obj.start_car()
slavia_obj.stop_car()