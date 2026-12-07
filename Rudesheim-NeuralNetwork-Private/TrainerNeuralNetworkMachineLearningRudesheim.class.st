Class {
	#name : 'TrainerNeuralNetworkMachineLearningRudesheim',
	#superclass : 'Object',
	#traits : 'TTrainerNeuralNetworkMachineLearningRudesheim',
	#classTraits : 'TTrainerNeuralNetworkMachineLearningRudesheim classTrait',
	#instVars : [
		'criterion',
		'learningRate',
		'stepFunction',
		'epochs'
	],
	#category : 'Rudesheim-NeuralNetwork-Private',
	#package : 'Rudesheim-NeuralNetwork-Private'
}

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim class >> defaultCriterion [
	^ Rudesheim MachineLearning NeuralNetwork Criterion MSE.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim class >> defaultEpochs [
	^ 1000.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim class >> defaultLearningRate [
	^ 0.01.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> criterion [
	^ criterion
		ifNil:
		[
			criterion := self defaultCriterion.
		].
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> defaultCriterion [
	^ self class defaultCriterion.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> defaultEpochs [
	^ self class defaultEpochs.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> defaultLearningRate [
	^ self class defaultLearningRate.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> epochs [
	^ epochs
		ifNil:
		[
			epochs := self defaultEpochs.
		].
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> epochs: anEpochCountInteger [
	epochs := anEpochCountInteger.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> learningRate [
	^ learningRate
		ifNil:
		[
			learningRate := self defaultLearningRate.
		].
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> learningRate: aRateFloat [
	"Plain SGD with aRateFloat. Drops any StepFunction set earlier, so the last one of
	learningRate: / stepFunction: wins."
	learningRate := aRateFloat.
	stepFunction := nil.
]

{ #category : 'initialization' }
TrainerNeuralNetworkMachineLearningRudesheim >> setCriterion: aTCriterionNeuralNetworkMachineLearningRudesheim [
	criterion := aTCriterionNeuralNetworkMachineLearningRudesheim.
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> stepFunction [
	^ stepFunction
		ifNil:
		[
			stepFunction :=
				Rudesheim MachineLearning NeuralNetwork StepFunction SGD
					learningRate:	self learningRate.
		].
]

{ #category : 'accessing' }
TrainerNeuralNetworkMachineLearningRudesheim >> stepFunction: aTStepFunctionNeuralNetworkMachineLearningRudesheim [
	stepFunction := aTStepFunctionNeuralNetworkMachineLearningRudesheim.
]
