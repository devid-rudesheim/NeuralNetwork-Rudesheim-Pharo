Class {
	#name : 'SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest',
	#superclass : 'BasicRudesheimTest',
	#category : 'Rudesheim-NeuralNetwork-Tests-StepFunction',
	#package : 'Rudesheim-NeuralNetwork-Private-Tests',
	#tag : 'StepFunction'
}

{ #category : 'accessing' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest class >> targetClass [
	^ SGDStepFunctionNeuralNetworkMachineLearningRudesheim.
]

{ #category : 'accessing' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest >> defaultBasicTarget [
	^ self targetClass
		learningRate:	0.1.
]

{ #category : 'tests' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest >> testLearningRateIsKept [
	self
		assert:	self basicTarget learningRate
		equals:	0.1.
]

{ #category : 'tests' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest >> testNamespaceReachesSGD [
	self
		assert:	Rudesheim MachineLearning NeuralNetwork StepFunction SGD
		equals:	self targetClass.
]

{ #category : 'tests' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest >> testValueFromGradientAppliesToCollections [
	|
		result
	|

	result :=
		self basicTarget
			valueFrom:	#( 1.0 2.0 3.0 )
			gradient:	#( 1.0 0.0 -2.0 ).

	self
		assert:	result size
		equals:	3.

	result
		with:	#( 0.9 2.0 3.2 )
		do:
		[ :left :right |
			self
				assert:	left
				closeTo:	right
				precision:	0.0001.
		].
]

{ #category : 'tests' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheimTest >> testValueFromGradientAppliesToNumbers [
	self
		assert:
		(
			self basicTarget
				valueFrom:	1.0
				gradient:	0.5
		)
		closeTo:	0.95
		precision:	0.0001.
]
