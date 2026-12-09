"
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim describes one extra scalar kernel argument of a StepFunction kernel (for SGD: float eta). The declaration text, the parameter type list and the argument value list are all derived from one list of these, so the three can never get out of order.
"
Class {
	#name : 'StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim',
	#superclass : 'Object',
	#traits : 'TShouldntNewRudesheim',
	#classTraits : 'TShouldntNewRudesheim classTrait',
	#instVars : [
		'name',
		'cTypeName',
		'parameterType',
		'value'
	],
	#category : 'Rudesheim-NeuralNetwork-OpenCL-Private',
	#package : 'Rudesheim-NeuralNetwork-OpenCL-Private'
}

{ #category : 'instance creation' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim class >> name: aNameString
cTypeName: aCTypeNameString
parameterType: aParameterTypeObject
value: aValueNumber [
	^ super new
		setName:	aNameString
		cTypeName:	aCTypeNameString
		parameterType:	aParameterTypeObject
		value:	aValueNumber;
		yourself.
]

{ #category : 'accessing' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> cTypeName [
	^ cTypeName.
]

{ #category : 'accessing' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> declaration [
	^ self cTypeName , ' ' , self name.
]

{ #category : 'accessing' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> name [
	^ name.
]

{ #category : 'accessing' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> parameterType [
	^ parameterType.
]

{ #category : 'initialization' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> setName: aNameString
cTypeName: aCTypeNameString
parameterType: aParameterTypeObject
value: aValueNumber [
	name := aNameString.
	cTypeName := aCTypeNameString.
	parameterType := aParameterTypeObject.
	value := aValueNumber.
]

{ #category : 'accessing' }
StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim >> value [
	^ value.
]
